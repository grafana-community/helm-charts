{{/*
Canonical pure deterministic configuration renderer, map merge, validation,
identity disjointness checks, and object emission helpers.
*/}}

{{/*
Recursively reject any surviving null (`invalid` kind) values in an application map or list.
Keys are sorted alphabetically for deterministic error reporting.
Params:
  value  = value to inspect
  path   = dotted path prefix for diagnostics
  roleId = role ID string for diagnostics
*/}}
{{- define "loki.config.checkNulls" -}}
{{- $v := .value -}}
{{- $path := .path -}}
{{- $roleId := .roleId -}}
{{- if kindIs "invalid" $v -}}
  {{- fail (printf "role %s: unsupported null value at %s; application-map nulls are not supported" $roleId $path) -}}
{{- else if kindIs "map" $v -}}
  {{- range $k := (keys $v | sortAlpha) -}}
    {{- $childPath := ternary (printf "%s.%s" $path $k) $k (ne $path "") -}}
    {{- $_ := include "loki.config.checkNulls" (dict "value" (index $v $k) "path" $childPath "roleId" $roleId) -}}
  {{- end -}}
{{- else if kindIs "slice" $v -}}
  {{- range $i, $elem := $v -}}
    {{- $childPath := printf "%s[%d]" $path $i -}}
    {{- $_ := include "loki.config.checkNulls" (dict "value" $elem "path" $childPath "roleId" $roleId) -}}
  {{- end -}}
{{- end -}}
{{- end -}}

{{/*
Internal helper: recursively merge `src` into freshly copied `dst`.
- Maps merge recursively; an empty map `{}` preserves inherited keys.
- Lists, scalars, and explicit `false`, `0`, `""`, and `[]` replace inherited values.
- All copied values are deep-copied so `src` is never mutated.
*/}}
{{- define "loki.config._mergeInto" -}}
{{- $dst := .dst -}}
{{- $src := .src -}}
{{- range $k := (keys $src | sortAlpha) -}}
  {{- $srcVal := index $src $k -}}
  {{- if and (hasKey $dst $k) (kindIs "map" (index $dst $k)) (kindIs "map" $srcVal) -}}
    {{- $_ := include "loki.config._mergeInto" (dict "dst" (index $dst $k) "src" $srcVal) -}}
  {{- else -}}
    {{- $_ := set $dst $k (deepCopy $srcVal) -}}
  {{- end -}}
{{- end -}}
{{- end -}}

{{/*
Pure copied recursive merge of `base` and `override` maps.
Returns the merged map as YAML without mutating either input.
Params:
  base     = base map
  override = override map
*/}}
{{- define "loki.config.merge" -}}
{{- $base := .base | default dict -}}
{{- $override := .override | default dict -}}
{{- $dst := deepCopy $base -}}
{{- $_ := include "loki.config._mergeInto" (dict "dst" $dst "src" $override) -}}
{{- toYaml $dst -}}
{{- end -}}

{{/*
Validate chart-owned wiring and protocol constraints on a parsed generated effective map.
Params:
  ctx    = root context
  desc   = role descriptor map
  meta   = resolved sourceMeta map
  parsed = parsed YAML map after the single tpl pass
*/}}
{{- define "loki.config.validateGenerated" -}}
{{- $ctx := .ctx -}}
{{- $desc := .desc -}}
{{- $meta := .meta -}}
{{- $parsed := .parsed -}}
{{- $roleId := $desc.roleId -}}

{{- /* Reject chart-owned module/topology fields */ -}}
{{- if hasKey $parsed "target" -}}
  {{- fail (printf "role %s: native field \"target\" is chart-owned and cannot be set in generated config" $roleId) -}}
{{- end -}}
{{- if hasKey $parsed "legacy_read_target" -}}
  {{- fail (printf "role %s: native field \"legacy_read_target\" is chart-owned and cannot be set in generated config" $roleId) -}}
{{- end -}}

{{- /* Server listener checks */ -}}
{{- if hasKey $parsed "server" -}}
  {{- if not (kindIs "map" $parsed.server) -}}
    {{- fail (printf "role %s: effective config.server must be a map" $roleId) -}}
  {{- end -}}
  {{- $srv := $parsed.server -}}
  {{- if hasKey $srv "http_listen_port" -}}
    {{- $p := include "loki.components._parsePort" (dict "value" $srv.http_listen_port "field" "server.http_listen_port" "roleId" $roleId) | int -}}
    {{- if ne $p (int $meta.ports.http) -}}
      {{- fail (printf "role %s: effective server.http_listen_port (%d) must match known HTTP port (%d)" $roleId $p (int $meta.ports.http)) -}}
    {{- end -}}
  {{- end -}}
  {{- if hasKey $srv "grpc_listen_port" -}}
    {{- $p := include "loki.components._parsePort" (dict "value" $srv.grpc_listen_port "field" "server.grpc_listen_port" "roleId" $roleId) | int -}}
    {{- if ne $p (int $meta.ports.grpc) -}}
      {{- fail (printf "role %s: effective server.grpc_listen_port (%d) must match known gRPC port (%d)" $roleId $p (int $meta.ports.grpc)) -}}
    {{- end -}}
  {{- end -}}
  {{- if hasKey $srv "http_listen_network" -}}
    {{- if not (and (kindIs "string" $srv.http_listen_network) (has $srv.http_listen_network (list "tcp" "tcp4" "tcp6"))) -}}
      {{- fail (printf "role %s: server.http_listen_network must be one of tcp, tcp4, tcp6 (got %v)" $roleId $srv.http_listen_network) -}}
    {{- end -}}
  {{- end -}}
  {{- if hasKey $srv "grpc_listen_network" -}}
    {{- if not (and (kindIs "string" $srv.grpc_listen_network) (has $srv.grpc_listen_network (list "tcp" "tcp4" "tcp6"))) -}}
      {{- fail (printf "role %s: server.grpc_listen_network must be one of tcp, tcp4, tcp6 (got %v)" $roleId $srv.grpc_listen_network) -}}
    {{- end -}}
  {{- end -}}
  {{- if hasKey $srv "http_tls_config" -}}
    {{- if or (not (kindIs "map" $srv.http_tls_config)) (gt (len $srv.http_tls_config) 0) -}}
      {{- fail (printf "role %s: non-empty server.http_tls_config is not supported in this release" $roleId) -}}
    {{- end -}}
  {{- end -}}
  {{- if hasKey $srv "grpc_tls_config" -}}
    {{- if or (not (kindIs "map" $srv.grpc_tls_config)) (gt (len $srv.grpc_tls_config) 0) -}}
      {{- fail (printf "role %s: non-empty server.grpc_tls_config is not supported in this release" $roleId) -}}
    {{- end -}}
  {{- end -}}
  {{- if hasKey $srv "http_path_prefix" -}}
    {{- if or (not (kindIs "string" $srv.http_path_prefix)) (ne $srv.http_path_prefix "") -}}
      {{- fail (printf "role %s: non-empty server.http_path_prefix is not supported in this release" $roleId) -}}
    {{- end -}}
  {{- end -}}
{{- end -}}

{{- /* Memberlist port and chart-owned advertisement checks */ -}}
{{- if hasKey $parsed "memberlist" -}}
  {{- if not (kindIs "map" $parsed.memberlist) -}}
    {{- fail (printf "role %s: effective config.memberlist must be a map" $roleId) -}}
  {{- end -}}
  {{- $ml := $parsed.memberlist -}}
  {{- if hasKey $ml "bind_port" -}}
    {{- $p := include "loki.components._parsePort" (dict "value" $ml.bind_port "field" "memberlist.bind_port" "roleId" $roleId) | int -}}
    {{- if ne $p (int $meta.ports.memberlist) -}}
      {{- fail (printf "role %s: effective memberlist.bind_port (%d) must match known memberlist port (%d)" $roleId $p (int $meta.ports.memberlist)) -}}
    {{- end -}}
  {{- end -}}
  {{- if hasKey $ml "advertise_port" -}}
    {{- $p := include "loki.components._parsePort" (dict "value" $ml.advertise_port "field" "memberlist.advertise_port" "roleId" $roleId) | int -}}
    {{- if ne $p (int $meta.ports.memberlist) -}}
      {{- fail (printf "role %s: memberlist.advertise_port (%d) conflicts with known memberlist port (%d); the chart owns memberlist port advertisement via CLI arguments" $roleId $p (int $meta.ports.memberlist)) -}}
    {{- end -}}
  {{- end -}}
{{- end -}}

{{- /* UI agreement for UI-eligible generated roles */ -}}
{{- if $desc.uiEligible -}}
  {{- $ui := index $ctx.Values "ui" | default dict -}}
  {{- $uiEnabled := and (kindIs "bool" $ui.enabled) $ui.enabled -}}
  {{- $nativeUi := false -}}
  {{- if hasKey $parsed "ui" -}}
    {{- if not (kindIs "map" $parsed.ui) -}}
      {{- fail (printf "role %s: effective config.ui must be a map" $roleId) -}}
    {{- end -}}
    {{- if hasKey $parsed.ui "enabled" -}}
      {{- if not (kindIs "bool" $parsed.ui.enabled) -}}
        {{- fail (printf "role %s: effective config.ui.enabled must be a boolean" $roleId) -}}
      {{- end -}}
      {{- $nativeUi = $parsed.ui.enabled -}}
    {{- end -}}
  {{- end -}}
  {{- if ne $nativeUi $uiEnabled -}}
    {{- fail (printf "role %s: native config.ui.enabled (%v) must match chart ui.enabled (%v)" $roleId $nativeUi $uiEnabled) -}}
  {{- end -}}
{{- end -}}
{{- end -}}

{{/*
Canonical pure deterministic renderer for a single Loki role.
Params:
  ctx    = root context
  roleId = canonical roleId string (e.g. "distributor", "single-binary", "ruler-querier")

Returns a YAML map:
  source: generated | external
  reference: { namespace, kind, name, key }
  ports: { http, grpc, memberlist }
  fileBytes: <canonical LF-terminated string> (generated only)
  checksum: <sha256 hex of fileBytes> (generated only)
*/}}
{{- define "loki.config.render" -}}
{{- $ctx := .ctx -}}
{{- $roleId := .roleId -}}
{{- $desc := include "loki.components.descriptor" $roleId | fromYaml -}}
{{- $meta := include "loki.components.sourceMeta" (dict "ctx" $ctx "descriptor" $desc) | fromYaml -}}

{{- if eq $meta.source "external" -}}
  {{- toYaml (dict
    "source" "external"
    "reference" $meta.reference
    "ports" $meta.ports
  ) -}}
{{- else -}}
  {{- $shared := dict -}}
  {{- if hasKey $ctx.Values "config" -}}
    {{- $_ := include "loki.config.checkNulls" (dict "value" $ctx.Values.config "path" "config" "roleId" $roleId) -}}
    {{- $shared = $ctx.Values.config -}}
  {{- end -}}
  {{- $comp := index $ctx.Values $desc.valuesKey | default dict -}}
  {{- $compCfg := dict -}}
  {{- if hasKey $comp "config" -}}
    {{- $_ := include "loki.config.checkNulls" (dict "value" $comp.config "path" (printf "%s.config" $desc.valuesKey) "roleId" $roleId) -}}
    {{- $compCfg = $comp.config -}}
  {{- end -}}

  {{- /* Deep-copy and merge without mutating .Values or caller context */ -}}
  {{- $merged := deepCopy $shared -}}
  {{- $_ := include "loki.config._mergeInto" (dict "dst" $merged "src" $compCfg) -}}

  {{- /* Normalize template metadata so output is independent of calling manifest */ -}}
  {{- $basePath := "" -}}
  {{- if and $ctx.Template $ctx.Template.BasePath -}}
    {{- $basePath = $ctx.Template.BasePath -}}
  {{- else -}}
    {{- $basePath = printf "%s/templates" $ctx.Chart.Name -}}
  {{- end -}}
  {{- $normCtx := dict
    "Release" $ctx.Release
    "Chart" $ctx.Chart
    "Values" $ctx.Values
    "Files" $ctx.Files
    "Capabilities" $ctx.Capabilities
    "Template" (dict "BasePath" $basePath "Name" (printf "%s/config.yaml" $basePath))
  -}}
  {{- if $ctx.Subcharts -}}
    {{- $_ := set $normCtx "Subcharts" $ctx.Subcharts -}}
  {{- end -}}

  {{- /* Single tpl pass, followed by strict YAML map parsing */ -}}
  {{- $templated := tpl (toYaml $merged) $normCtx -}}
  {{- $parsed := fromYaml $templated -}}
  {{- if or (not (kindIs "map" $parsed)) (hasKey $parsed "Error") -}}
    {{- $errMsg := "rendered configuration must be a YAML map" -}}
    {{- if and (kindIs "map" $parsed) (hasKey $parsed "Error") -}}
      {{- $errMsg = toString (index $parsed "Error") -}}
    {{- end -}}
    {{- fail (printf "role %s: rendered configuration is not a valid YAML map: %s" $roleId $errMsg) -}}
  {{- end -}}

  {{- /* Reject any nulls introduced by templating */ -}}
  {{- $_ := include "loki.config.checkNulls" (dict "value" $parsed "path" "config" "roleId" $roleId) -}}

  {{- /* Apply generated native-field contract checks */ -}}
  {{- $_ := include "loki.config.validateGenerated" (dict "ctx" $ctx "desc" $desc "meta" $meta "parsed" $parsed) -}}

  {{- /* Canonical LF-only serialization with exactly one trailing newline */ -}}
  {{- $serialized := toYaml $parsed | replace "\r\n" "\n" | replace "\r" "\n" | trimSuffix "\n" -}}
  {{- $fileBytes := printf "%s\n" $serialized -}}
  {{- $checksum := sha256sum $fileBytes -}}

  {{- toYaml (dict
    "source" "generated"
    "reference" $meta.reference
    "ports" $meta.ports
    "fileBytes" $fileBytes
    "checksum" $checksum
  ) -}}
{{- end -}}
{{- end -}}

{{/*
Validate that generated main-config identities and selected external references are
disjoint by namespace/kind/name within this chart instance (regardless of data key).
*/}}
{{- define "loki.config.validateIdentities" -}}
{{- $ctx := . -}}
{{- $active := (include "loki.components.activeRoles" $ctx | fromYaml).roles -}}
{{- $genIds := dict -}}
{{- $extIds := dict -}}
{{- range $active -}}
  {{- $meta := include "loki.components.sourceMeta" (dict "ctx" $ctx "descriptor" .) | fromYaml -}}
  {{- $id := printf "%s/%s/%s" $meta.reference.namespace $meta.reference.kind $meta.reference.name -}}
  {{- if eq $meta.source "generated" -}}
    {{- $_ := set $genIds $id .roleId -}}
  {{- else -}}
    {{- $_ := set $extIds $id .roleId -}}
  {{- end -}}
{{- end -}}
{{- range $id := (keys $genIds | sortAlpha) -}}
  {{- if hasKey $extIds $id -}}
    {{- fail (printf "configuration object identity %s is both generated (role %s) and referenced as external existingConfig (role %s); generated and external identities must be disjoint" $id (index $genIds $id) (index $extIds $id)) -}}
  {{- end -}}
{{- end -}}
{{- end -}}

{{/*
Emit unique generated main configuration objects in canonical registry order.
Deduplicates the shared base object across empty-override roles and fails if
duplicate identities ever produce differing bytes.
*/}}
{{- define "loki.config.emit" -}}
{{- $ctx := . -}}
{{- $_ := include "loki.config.validateIdentities" $ctx -}}
{{- $active := (include "loki.components.activeRoles" $ctx | fromYaml).roles -}}
{{- $emitted := dict -}}
{{- $first := true -}}
{{- range $active -}}
  {{- $desc := . -}}
  {{- $meta := include "loki.components.sourceMeta" (dict "ctx" $ctx "descriptor" $desc) | fromYaml -}}
  {{- if eq $meta.source "generated" -}}
    {{- $rendered := include "loki.config.render" (dict "ctx" $ctx "roleId" $desc.roleId) | fromYaml -}}
    {{- $id := printf "%s/%s/%s" $rendered.reference.namespace $rendered.reference.kind $rendered.reference.name -}}
    {{- if hasKey $emitted $id -}}
      {{- if ne (index $emitted $id) $rendered.fileBytes -}}
        {{- fail (printf "duplicate generated configuration identity %s produced differing bytes" $id) -}}
      {{- end -}}
    {{- else -}}
      {{- $_ := set $emitted $id $rendered.fileBytes -}}
      {{- if not $first }}
---
      {{- end -}}
      {{- $first = false }}
apiVersion: v1
kind: {{ $rendered.reference.kind }}
metadata:
  name: {{ $rendered.reference.name | quote }}
  namespace: {{ $rendered.reference.namespace | quote }}
  labels:
    {{- include "loki.labels" $ctx | nindent 4 }}
    {{- if $meta.hasOverride }}
    app.kubernetes.io/component: {{ $desc.roleId }}
    {{- end }}
data:
      {{- if eq $rendered.reference.kind "Secret" }}
  {{ $rendered.reference.key }}: {{ $rendered.fileBytes | b64enc }}
      {{- else }}
  {{ $rendered.reference.key }}: |
        {{- $rendered.fileBytes | trimSuffix "\n" | nindent 4 }}
      {{- end }}
    {{- end -}}
  {{- end -}}
{{- end -}}
{{- end -}}

{{/*
Validate user-supplied extraArgs (list or map) against the 23 chart-owned reserved flag names
and dynamic/env-expanded flag tokens.
Params:
  args   = slice or map of user-supplied arguments
  source = human-readable values path for diagnostics (e.g. "global.extraArgs", "distributor.extraArgs")
*/}}
{{- define "loki.config.validateArgs" -}}
{{- $args := .args -}}
{{- $source := .source | default "extraArgs" -}}
{{- $reserved := list
  "config.file"
  "config.expand-env"
  "target"
  "legacy-read-mode"
  "memberlist.advertise-addr"
  "memberlist.advertise-port"
  "server.http-listen-port"
  "server.grpc-listen-port"
  "server.http-listen-network"
  "server.grpc-listen-network"
  "server.http-listen-address"
  "server.grpc-listen-address"
  "memberlist.bind-port"
  "memberlist.bind-addr"
  "server.path-prefix"
  "server.http-tls-cert-path"
  "server.http-tls-key-path"
  "server.http-tls-client-auth"
  "server.http-tls-ca-path"
  "server.grpc-tls-cert-path"
  "server.grpc-tls-key-path"
  "server.grpc-tls-client-auth"
  "server.grpc-tls-ca-path"
-}}
{{- if kindIs "slice" $args -}}
  {{- range $idx, $raw := $args -}}
    {{- $tok := toString $raw -}}
    {{- if hasPrefix "$" $tok -}}
      {{- fail (printf "%s[%d]: dynamic or env-expanded argument token %q is not allowed; use a literal flag name with assignment-form value" $source $idx $tok) -}}
    {{- end -}}
    {{- if hasPrefix "-" $tok -}}
      {{- $stripped := trimPrefix "-" (trimPrefix "-" $tok) -}}
      {{- $name := (splitList "=" $stripped) | first -}}
      {{- if contains "$" $name -}}
        {{- fail (printf "%s[%d]: dynamic flag name in %q is not allowed; use a literal flag name with assignment-form value" $source $idx $tok) -}}
      {{- end -}}
      {{- if has $name $reserved -}}
        {{- fail (printf "%s[%d]: flag %q is chart-owned and cannot be overridden via extraArgs" $source $idx $name) -}}
      {{- end -}}
    {{- end -}}
  {{- end -}}
{{- else if kindIs "map" $args -}}
  {{- range $k := (keys $args | sortAlpha) -}}
    {{- $stripped := trimPrefix "-" (trimPrefix "-" $k) -}}
    {{- $name := (splitList "=" $stripped) | first -}}
    {{- if contains "$" $name -}}
      {{- fail (printf "%s.%s: dynamic flag name is not allowed; use a literal flag name" $source $k) -}}
    {{- end -}}
    {{- if has $name $reserved -}}
      {{- fail (printf "%s.%s: flag %q is chart-owned and cannot be overridden via extraArgs" $source $k $name) -}}
    {{- end -}}
  {{- end -}}
{{- end -}}
{{- end -}}
