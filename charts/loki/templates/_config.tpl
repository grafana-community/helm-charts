{{/*
Pure configuration merge, single-pass tpl renderer, and ConfigMap/Secret emitter.
*/}}

{{- define "loki.config._mergeInto" -}}
{{- $dst := .dst -}}
{{- $src := .src -}}
{{- range $k := (keys $src | sortAlpha) -}}
  {{- $srcVal := index $src $k -}}
  {{- if kindIs "invalid" $srcVal -}}
    {{- $_ := unset $dst $k -}}
  {{- else if and (hasKey $dst $k) (kindIs "map" (index $dst $k)) (kindIs "map" $srcVal) -}}
    {{- $_ := include "loki.config._mergeInto" (dict "dst" (index $dst $k) "src" $srcVal) -}}
  {{- else -}}
    {{- $_ := set $dst $k (deepCopy $srcVal) -}}
  {{- end -}}
{{- end -}}
{{- end -}}

{{- define "loki.config.merge" -}}
{{- $dst := deepCopy (.base | default dict) -}}
{{- $_ := include "loki.config._mergeInto" (dict "dst" $dst "src" (.override | default dict)) -}}
{{- toYaml $dst -}}
{{- end -}}

{{/*
Render configuration for a single role by evaluating and merging layers in order:
cache defaults < config < extraConfig < <component>.config < <component>.extraConfig,
then serializing canonically and computing the SHA-256 checksum.
*/}}
{{- define "loki.config.render" -}}
{{- $ctx := .ctx -}}
{{- $roleId := .roleId -}}
{{- $desc := include "loki.components.descriptor" $roleId | fromYaml -}}
{{- $meta := include "loki.components.sourceMeta" (dict "ctx" $ctx "descriptor" $desc) | fromYaml -}}

{{- if eq $meta.source "external" -}}
  {{- toYaml (dict "source" "external" "reference" $meta.reference) -}}
{{- else -}}
  {{- /* Seed chart-managed memcached addresses when caches are enabled; user config layers win. */ -}}
  {{- $parsed := dict -}}
  {{- $memcached := index $ctx.Values "memcached" | default dict -}}
  {{- if $memcached.enabled -}}
    {{- $ns := include "loki.namespace" $ctx -}}
    {{- $global := index $ctx.Values "global" | default dict -}}
    {{- $domain := $global.clusterDomain | default "cluster.local" -}}
    {{- $chunksCache := index $ctx.Values "chunksCache" | default dict -}}
    {{- if $chunksCache.enabled -}}
      {{- $svc := include "loki.resourceName" (dict "ctx" $ctx "component" "chunks-cache" "suffix" ($chunksCache.suffix | default "")) -}}
      {{- $_ := include "loki.config._mergeInto" (dict "dst" $parsed "src" (dict "chunk_store_config" (dict "chunk_cache_config" (dict "memcached_client" (dict "addresses" (printf "dnssrvnoa+_memcached-client._tcp.%s.%s.svc.%s" $svc $ns $domain)))))) -}}
      {{- $chunksCacheL2 := index $chunksCache "l2" | default dict -}}
      {{- if $chunksCacheL2.enabled -}}
        {{- $svcL2 := include "loki.resourceName" (dict "ctx" $ctx "component" "chunks-cache" "suffix" ($chunksCacheL2.suffix | default "")) -}}
        {{- $_ := include "loki.config._mergeInto" (dict "dst" $parsed "src" (dict "chunk_store_config" (dict "chunk_cache_config_l2" (dict "memcached_client" (dict "addresses" (printf "dnssrvnoa+_memcached-client._tcp.%s.%s.svc.%s" $svcL2 $ns $domain)))))) -}}
      {{- end -}}
    {{- end -}}
    {{- $resultsCache := index $ctx.Values "resultsCache" | default dict -}}
    {{- if $resultsCache.enabled -}}
      {{- $svc := include "loki.resourceName" (dict "ctx" $ctx "component" "results-cache" "suffix" ($resultsCache.suffix | default "")) -}}
      {{- $_ := include "loki.config._mergeInto" (dict "dst" $parsed "src" (dict "query_range" (dict "results_cache" (dict "cache" (dict "memcached_client" (dict "addresses" (printf "dnssrvnoa+_memcached-client._tcp.%s.%s.svc.%s" $svc $ns $domain))))))) -}}
    {{- end -}}
  {{- end -}}

  {{- /* Evaluate and merge layers in precedence order: cache defaults < config < extraConfig < component.config < component.extraConfig */ -}}
  {{- $configParsed := tpl (toYaml (deepCopy ($ctx.Values.config | default dict))) $ctx | fromYaml -}}
  {{- if or (not (kindIs "map" $configParsed)) (hasKey $configParsed "Error") -}}
    {{- fail (printf "role %s: rendered configuration is not a valid YAML map: %v" $roleId (index $configParsed "Error")) -}}
  {{- end -}}
  {{- $_ := include "loki.config._mergeInto" (dict "dst" $parsed "src" $configParsed) -}}

  {{- $extraGlobal := $ctx.Values.extraConfig | default "" -}}
  {{- if not (empty $extraGlobal) -}}
    {{- $extraParsed := tpl $extraGlobal $ctx | fromYaml -}}
    {{- if or (not (kindIs "map" $extraParsed)) (hasKey $extraParsed "Error") -}}
      {{- fail (printf "role %s: rendered extraConfig is not a valid YAML map: %v" $roleId (index $extraParsed "Error")) -}}
    {{- end -}}
    {{- $_ := include "loki.config._mergeInto" (dict "dst" $parsed "src" $extraParsed) -}}
  {{- end -}}

  {{- $comp := index $ctx.Values $desc.valuesKey | default dict -}}
  {{- if and (kindIs "map" $comp.config) (gt (len $comp.config) 0) -}}
    {{- $compParsed := tpl (toYaml (deepCopy $comp.config)) $ctx | fromYaml -}}
    {{- if or (not (kindIs "map" $compParsed)) (hasKey $compParsed "Error") -}}
      {{- fail (printf "role %s: rendered %s.config is not a valid YAML map: %v" $roleId $desc.valuesKey (index $compParsed "Error")) -}}
    {{- end -}}
    {{- $_ := include "loki.config._mergeInto" (dict "dst" $parsed "src" $compParsed) -}}
  {{- end -}}

  {{- $extraComp := $comp.extraConfig | default "" -}}
  {{- if not (empty $extraComp) -}}
    {{- $extraCompParsed := tpl $extraComp $ctx | fromYaml -}}
    {{- if or (not (kindIs "map" $extraCompParsed)) (hasKey $extraCompParsed "Error") -}}
      {{- fail (printf "role %s: rendered %s.extraConfig is not a valid YAML map: %v" $roleId $desc.valuesKey (index $extraCompParsed "Error")) -}}
    {{- end -}}
    {{- $_ := include "loki.config._mergeInto" (dict "dst" $parsed "src" $extraCompParsed) -}}
  {{- end -}}

  {{- $fileBytes := printf "%s\n" (toYaml $parsed | replace "\r\n" "\n" | replace "\r" "\n" | trimSuffix "\n") -}}
  {{- toYaml (dict
    "source" "generated"
    "reference" $meta.reference
    "fileBytes" $fileBytes
    "checksum" (sha256sum $fileBytes)
  ) -}}
{{- end -}}
{{- end -}}

{{/*
Emit deduplicated generated ConfigMap/Secret objects in canonical registry order.
*/}}
{{- define "loki.config.emit" -}}
{{- $ctx := . -}}
{{- $emitted := dict -}}
{{- $first := true -}}
{{- range (include "loki.components.activeRoles" $ctx | fromYaml).roles -}}
  {{- $desc := . -}}
  {{- $meta := include "loki.components.sourceMeta" (dict "ctx" $ctx "descriptor" $desc) | fromYaml -}}
  {{- if eq $meta.source "generated" -}}
    {{- $id := printf "%s/%s/%s" $meta.reference.namespace $meta.reference.kind $meta.reference.name -}}
    {{- if not (hasKey $emitted $id) -}}
      {{- $rendered := include "loki.config.render" (dict "ctx" $ctx "roleId" $desc.roleId) | fromYaml -}}
      {{- $_ := set $emitted $id true -}}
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
