{{/*
Canonical Loki process component registry and pure source/port metadata helpers.
This file is the single production authority for the 27 Loki process roles,
their activation rules, source metadata, known ports, and UI eligibility.
None of the helpers here evaluate application templates or inspect unused
shared application values for external roles.
*/}}

{{/*
Return the canonical ordered list of all 27 Loki process role descriptors.
Wrapped in a map (`roles: [...]`) so callers can reliably parse with `fromYaml`.
*/}}
{{- define "loki.components.registry" -}}
roles:
  - valuesKey: singleBinary
    roleId: single-binary
    target: all
    mode: Monolithic
    enablement: default-true
    memberlist: true
    uiEligible: true
  - valuesKey: read
    roleId: read
    target: read
    mode: SimpleScalable
    enablement: default-true
    memberlist: true
    uiEligible: true
  - valuesKey: write
    roleId: write
    target: write
    mode: SimpleScalable
    enablement: default-true
    memberlist: true
    uiEligible: false
  - valuesKey: backend
    roleId: backend
    target: backend
    mode: SimpleScalable
    enablement: default-true
    memberlist: true
    uiEligible: false
  - valuesKey: ingester
    roleId: ingester
    target: ingester
    mode: Distributed
    enablement: default-true
    memberlist: true
    uiEligible: false
  - valuesKey: distributor
    roleId: distributor
    target: distributor
    mode: Distributed
    enablement: default-true
    memberlist: true
    uiEligible: false
  - valuesKey: querier
    roleId: querier
    target: querier
    mode: Distributed
    enablement: default-true
    memberlist: true
    uiEligible: true
  - valuesKey: queryFrontend
    roleId: query-frontend
    target: query-frontend
    mode: Distributed
    enablement: default-true
    memberlist: false
    uiEligible: true
  - valuesKey: queryScheduler
    roleId: query-scheduler
    target: query-scheduler
    mode: Distributed
    enablement: default-true
    memberlist: false
    uiEligible: false
  - valuesKey: indexGateway
    roleId: index-gateway
    target: index-gateway
    mode: Distributed
    enablement: default-true
    memberlist: false
    uiEligible: false
  - valuesKey: compactor
    roleId: compactor
    target: compactor
    mode: Distributed
    enablement: default-true
    memberlist: true
    uiEligible: false
  - valuesKey: ruler
    roleId: ruler
    target: ruler
    mode: Distributed
    enablement: default-true
    memberlist: true
    uiEligible: false
  - valuesKey: rulerQuerier
    roleId: ruler-querier
    target: querier
    mode: DedicatedRuler
    enablement: default-true
    memberlist: true
    uiEligible: false
  - valuesKey: rulerQueryFrontend
    roleId: ruler-query-frontend
    target: query-frontend
    mode: DedicatedRuler
    enablement: default-true
    memberlist: false
    uiEligible: false
  - valuesKey: rulerQueryScheduler
    roleId: ruler-query-scheduler
    target: query-scheduler
    mode: DedicatedRuler
    enablement: default-true
    memberlist: false
    uiEligible: false
  - valuesKey: bloomBuilder
    roleId: bloom-builder
    target: bloom-builder
    mode: Distributed
    enablement: opt-in-false
    memberlist: false
    uiEligible: false
  - valuesKey: bloomGateway
    roleId: bloom-gateway
    target: bloom-gateway
    mode: Distributed
    enablement: opt-in-false
    memberlist: false
    uiEligible: false
  - valuesKey: bloomPlanner
    roleId: bloom-planner
    target: bloom-planner
    mode: Distributed
    enablement: opt-in-false
    memberlist: false
    uiEligible: false
  - valuesKey: patternIngester
    roleId: pattern-ingester
    target: pattern-ingester
    mode: Distributed
    enablement: opt-in-false
    memberlist: true
    uiEligible: false
  - valuesKey: dataobjBuilder
    roleId: dataobj-builder
    target: dataobj-builder
    mode: Distributed
    enablement: opt-in-false
    memberlist: false
    uiEligible: false
  - valuesKey: dataobjCompactionPlanner
    roleId: dataobj-compaction-planner
    target: dataobj-compaction-planner
    mode: Distributed
    enablement: opt-in-false
    memberlist: false
    uiEligible: false
  - valuesKey: dataobjCompactionWorker
    roleId: dataobj-compaction-worker
    target: dataobj-compaction-worker
    mode: Distributed
    enablement: opt-in-false
    memberlist: false
    uiEligible: false
  - valuesKey: loglineIndexBuilder
    roleId: logline-index-builder
    target: logline-index-builder
    mode: Distributed
    enablement: opt-in-false
    memberlist: true
    uiEligible: false
  - valuesKey: loglineScheduler
    roleId: logline-scheduler
    target: logline-scheduler
    mode: Distributed
    enablement: opt-in-false
    memberlist: false
    uiEligible: false
  - valuesKey: loglineCompactor
    roleId: logline-compactor
    target: logline-compactor
    mode: Distributed
    enablement: opt-in-false
    memberlist: false
    uiEligible: false
  - valuesKey: overridesExporter
    roleId: overrides-exporter
    target: overrides-exporter
    mode: Distributed
    enablement: opt-in-false
    memberlist: false
    uiEligible: false
  - valuesKey: tableManager
    roleId: table-manager
    target: table-manager
    mode: OptInAny
    enablement: opt-in-false
    memberlist: true
    uiEligible: false
{{- end -}}

{{/*
Look up a single role descriptor by roleId (string or dict with roleId / valuesKey).
Fails if no matching role is registered.
*/}}
{{- define "loki.components.descriptor" -}}
{{- $roleId := "" -}}
{{- $valuesKey := "" -}}
{{- if kindIs "string" . -}}
  {{- $roleId = . -}}
{{- else if kindIs "map" . -}}
  {{- $roleId = .roleId | default "" -}}
  {{- $valuesKey = .valuesKey | default "" -}}
{{- else -}}
  {{- fail "loki.components.descriptor requires a roleId string or a map with roleId/valuesKey" -}}
{{- end -}}
{{- $roles := (include "loki.components.registry" . | fromYaml).roles -}}
{{- $found := dict -}}
{{- range $roles -}}
  {{- if or (and $roleId (eq .roleId $roleId)) (and $valuesKey (eq .valuesKey $valuesKey)) -}}
    {{- $found = . -}}
  {{- end -}}
{{- end -}}
{{- if not $found -}}
  {{- fail (printf "unknown Loki component descriptor (roleId=%q, valuesKey=%q)" $roleId $valuesKey) -}}
{{- end -}}
{{- toYaml $found -}}
{{- end -}}

{{/*
Declared deployment-mode predicates (topology-only; no storage-config inference).
*/}}
{{- define "loki.components.modeIsMonolithic" -}}
{{- $mode := .Values.deploymentMode | default "" -}}
{{- if has $mode (list "SingleBinary" "Monolithic" "SingleBinary<->SimpleScalable" "Monolithic<->SimpleScalable") -}}true{{- end -}}
{{- end -}}

{{- define "loki.components.modeIsScalable" -}}
{{- $mode := .Values.deploymentMode | default "" -}}
{{- if has $mode (list "SimpleScalable" "SingleBinary<->SimpleScalable" "Monolithic<->SimpleScalable" "SimpleScalable<->Distributed") -}}true{{- end -}}
{{- end -}}

{{- define "loki.components.modeIsDistributed" -}}
{{- $mode := .Values.deploymentMode | default "" -}}
{{- if has $mode (list "Distributed" "SimpleScalable<->Distributed") -}}true{{- end -}}
{{- end -}}

{{- define "loki.components.dedicatedRulerEnabled" -}}
{{- if eq (include "loki.components.modeIsDistributed" .) "true" -}}
  {{- $ruler := index .Values "ruler" | default dict -}}
  {{- $rulerEnabled := kindIs "bool" $ruler.enabled | ternary $ruler.enabled true -}}
  {{- $dedicated := and (kindIs "bool" $ruler.remoteEvaluationDedicatedQueryPath) $ruler.remoteEvaluationDedicatedQueryPath -}}
  {{- if and $rulerEnabled $dedicated -}}true{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Return "true" when a role is active under declared deployment mode and component controls.
Params:
  ctx = root context
  roleId = role ID string (optional if descriptor is provided)
  descriptor = role descriptor map (optional if roleId is provided)
*/}}
{{- define "loki.components.isActive" -}}
{{- $ctx := .ctx -}}
{{- $desc := .descriptor -}}
{{- if not $desc -}}
  {{- $desc = include "loki.components.descriptor" .roleId | fromYaml -}}
{{- end -}}
{{- $modeMatch := false -}}
{{- if eq $desc.mode "Monolithic" -}}
  {{- $modeMatch = eq (include "loki.components.modeIsMonolithic" $ctx) "true" -}}
{{- else if eq $desc.mode "SimpleScalable" -}}
  {{- $modeMatch = eq (include "loki.components.modeIsScalable" $ctx) "true" -}}
{{- else if eq $desc.mode "Distributed" -}}
  {{- $modeMatch = eq (include "loki.components.modeIsDistributed" $ctx) "true" -}}
{{- else if eq $desc.mode "DedicatedRuler" -}}
  {{- $modeMatch = eq (include "loki.components.dedicatedRulerEnabled" $ctx) "true" -}}
{{- else if eq $desc.mode "OptInAny" -}}
  {{- $modeMatch = true -}}
{{- end -}}
{{- if $modeMatch -}}
  {{- $comp := index $ctx.Values $desc.valuesKey | default dict -}}
  {{- if eq $desc.enablement "default-true" -}}
    {{- if (kindIs "bool" $comp.enabled | ternary $comp.enabled true) -}}true{{- end -}}
  {{- else -}}
    {{- if and (kindIs "bool" $comp.enabled) $comp.enabled -}}true{{- end -}}
  {{- end -}}
{{- end -}}
{{- end -}}

{{/*
Return the ordered list of active role descriptors for the given root context.
Wrapped in a map (`roles: [...]`) for reliable `fromYaml` parsing.
*/}}
{{- define "loki.components.activeRoles" -}}
{{- $ctx := . -}}
{{- $roles := (include "loki.components.registry" $ctx | fromYaml).roles -}}
{{- $active := list -}}
{{- range $roles -}}
  {{- if eq (include "loki.components.isActive" (dict "ctx" $ctx "descriptor" .)) "true" -}}
    {{- $active = append $active . -}}
  {{- end -}}
{{- end -}}
{{- toYaml (dict "roles" $active) -}}
{{- end -}}

{{/*
Compute the executable -target= value for a role, appending ",ui" when the role is
UI-eligible and chart ui.enabled is explicitly true.
Params:
  ctx = root context
  roleId = role ID string (or descriptor)
*/}}
{{- define "loki.components.executableTarget" -}}
{{- $ctx := .ctx -}}
{{- $desc := .descriptor -}}
{{- if not $desc -}}
  {{- $desc = include "loki.components.descriptor" .roleId | fromYaml -}}
{{- end -}}
{{- $ui := index $ctx.Values "ui" | default dict -}}
{{- $uiEnabled := and (kindIs "bool" $ui.enabled) $ui.enabled -}}
{{- if and $desc.uiEligible $uiEnabled -}}
  {{- printf "%s,ui" $desc.target -}}
{{- else -}}
  {{- $desc.target -}}
{{- end -}}
{{- end -}}

{{/*
Internal helper: validate a literal integer TCP/UDP port in 1..65535.
*/}}
{{- define "loki.components._parsePort" -}}
{{- $v := .value -}}
{{- $field := .field -}}
{{- $roleId := .roleId -}}
{{- if not (or (kindIs "int" $v) (kindIs "int64" $v) (kindIs "float64" $v)) -}}
  {{- fail (printf "role %s: %s must be a literal integer between 1 and 65535 (got %s)" $roleId $field (kindOf $v)) -}}
{{- end -}}
{{- $intVal := int $v -}}
{{- if ne (float64 $intVal) (float64 $v) -}}
  {{- fail (printf "role %s: %s must be an integer between 1 and 65535 (got %v)" $roleId $field $v) -}}
{{- end -}}
{{- if or (lt $intVal 1) (gt $intVal 65535) -}}
  {{- fail (printf "role %s: %s must be between 1 and 65535 (got %d)" $roleId $field $intVal) -}}
{{- end -}}
{{- $intVal -}}
{{- end -}}

{{/*
Internal helper: validate a Kubernetes DNS-1123 subdomain object name (1..253 chars).
*/}}
{{- define "loki.components._validateObjectName" -}}
{{- $name := .name -}}
{{- $context := .context -}}
{{- if not (kindIs "string" $name) -}}
  {{- fail (printf "%s must be a string" $context) -}}
{{- end -}}
{{- if or (eq (len $name) 0) (gt (len $name) 253) -}}
  {{- fail (printf "%s %q must be between 1 and 253 characters" $context $name) -}}
{{- end -}}
{{- if not (regexMatch "^[a-z0-9]([-a-z0-9]*[a-z0-9])?(\\.[a-z0-9]([-a-z0-9]*[a-z0-9])?)*$" $name) -}}
  {{- fail (printf "%s %q is not a valid Kubernetes DNS-1123 subdomain name" $context $name) -}}
{{- end -}}
{{- end -}}

{{/*
Internal helper: resolve shared generated ports from .Values.config without running tpl.
*/}}
{{- define "loki.components._sharedGeneratedPorts" -}}
{{- $ctx := .ctx -}}
{{- $roleId := .roleId -}}
{{- $shared := dict -}}
{{- if hasKey $ctx.Values "config" -}}
  {{- if kindIs "invalid" $ctx.Values.config -}}
    {{- fail (printf "role %s: unsupported null value at config; application-map nulls are not supported" $roleId) -}}
  {{- end -}}
  {{- if not (kindIs "map" $ctx.Values.config) -}}
    {{- fail (printf "role %s: config must be a map" $roleId) -}}
  {{- end -}}
  {{- $shared = $ctx.Values.config -}}
{{- end -}}
{{- $http := 3100 -}}
{{- $grpc := 9095 -}}
{{- $memberlist := 7946 -}}
{{- if hasKey $shared "server" -}}
  {{- if kindIs "invalid" $shared.server -}}
    {{- fail (printf "role %s: unsupported null value at config.server; application-map nulls are not supported" $roleId) -}}
  {{- end -}}
  {{- if kindIs "map" $shared.server -}}
    {{- if hasKey $shared.server "http_listen_port" -}}
      {{- if kindIs "invalid" $shared.server.http_listen_port -}}
        {{- fail (printf "role %s: unsupported null value at config.server.http_listen_port; application-map nulls are not supported" $roleId) -}}
      {{- end -}}
      {{- $http = include "loki.components._parsePort" (dict "value" $shared.server.http_listen_port "field" "config.server.http_listen_port" "roleId" $roleId) | int -}}
    {{- end -}}
    {{- if hasKey $shared.server "grpc_listen_port" -}}
      {{- if kindIs "invalid" $shared.server.grpc_listen_port -}}
        {{- fail (printf "role %s: unsupported null value at config.server.grpc_listen_port; application-map nulls are not supported" $roleId) -}}
      {{- end -}}
      {{- $grpc = include "loki.components._parsePort" (dict "value" $shared.server.grpc_listen_port "field" "config.server.grpc_listen_port" "roleId" $roleId) | int -}}
    {{- end -}}
  {{- end -}}
{{- end -}}
{{- if hasKey $shared "memberlist" -}}
  {{- if kindIs "invalid" $shared.memberlist -}}
    {{- fail (printf "role %s: unsupported null value at config.memberlist; application-map nulls are not supported" $roleId) -}}
  {{- end -}}
  {{- if kindIs "map" $shared.memberlist -}}
    {{- if hasKey $shared.memberlist "bind_port" -}}
      {{- if kindIs "invalid" $shared.memberlist.bind_port -}}
        {{- fail (printf "role %s: unsupported null value at config.memberlist.bind_port; application-map nulls are not supported" $roleId) -}}
      {{- end -}}
      {{- $memberlist = include "loki.components._parsePort" (dict "value" $shared.memberlist.bind_port "field" "config.memberlist.bind_port" "roleId" $roleId) | int -}}
    {{- end -}}
  {{- end -}}
{{- end -}}
{{- toYaml (dict "http" $http "grpc" $grpc "memberlist" $memberlist) -}}
{{- end -}}

{{/*
Pure metadata stage: resolve source selection, object reference, and known ports for a role
without evaluating application templates or inspecting unused shared application values.
Params:
  ctx = root context
  roleId = role ID string (optional if descriptor is provided)
  descriptor = role descriptor map (optional if roleId is provided)
*/}}
{{- define "loki.components.sourceMeta" -}}
{{- $ctx := .ctx -}}
{{- $desc := .descriptor -}}
{{- if not $desc -}}
  {{- $desc = include "loki.components.descriptor" .roleId | fromYaml -}}
{{- end -}}
{{- $roleId := $desc.roleId -}}
{{- $valuesKey := $desc.valuesKey -}}
{{- $comp := index $ctx.Values $valuesKey | default dict -}}
{{- $namespace := include "loki.namespace" $ctx -}}

{{- /* Source selection: non-null component existingConfig > non-null global existingConfig > generated */ -}}
{{- $source := "generated" -}}
{{- $extRef := dict -}}
{{- $extPath := "" -}}
{{- if and (hasKey $comp "existingConfig") (not (kindIs "invalid" $comp.existingConfig)) -}}
  {{- $source = "external" -}}
  {{- $extRef = $comp.existingConfig -}}
  {{- $extPath = printf "%s.existingConfig" $valuesKey -}}
{{- else if and (hasKey $ctx.Values "existingConfig") (not (kindIs "invalid" $ctx.Values.existingConfig)) -}}
  {{- $source = "external" -}}
  {{- $extRef = $ctx.Values.existingConfig -}}
  {{- $extPath = "existingConfig" -}}
{{- end -}}

{{- if eq $source "external" -}}
  {{- /* Validate external reference shape; empty maps and booleans are errors, not reset syntax */ -}}
  {{- if not (kindIs "map" $extRef) -}}
    {{- fail (printf "role %s: %s must be an object with kind, name, and key (got %s; empty objects and booleans are not valid reset syntax)" $roleId $extPath (kindOf $extRef)) -}}
  {{- end -}}
  {{- if eq (len $extRef) 0 -}}
    {{- fail (printf "role %s: %s cannot be an empty map; provide kind, name, and key or set to null to inherit" $roleId $extPath) -}}
  {{- end -}}
  {{- $extKind := index $extRef "kind" -}}
  {{- if not (and (kindIs "string" $extKind) (has $extKind (list "ConfigMap" "Secret"))) -}}
    {{- fail (printf "role %s: %s.kind must be \"ConfigMap\" or \"Secret\"" $roleId $extPath) -}}
  {{- end -}}
  {{- $extName := index $extRef "name" -}}
  {{- if not (and (kindIs "string" $extName) (gt (len $extName) 0)) -}}
    {{- fail (printf "role %s: %s.name must be a non-empty string" $roleId $extPath) -}}
  {{- end -}}
  {{- $_ := include "loki.components._validateObjectName" (dict "name" $extName "context" (printf "role %s: %s.name" $roleId $extPath)) -}}
  {{- $extKey := index $extRef "key" -}}
  {{- if not (and (kindIs "string" $extKey) (gt (len $extKey) 0)) -}}
    {{- fail (printf "role %s: %s.key must be a non-empty string" $roleId $extPath) -}}
  {{- end -}}
  {{- /* Reject non-empty component config override when role resolves to external */ -}}
  {{- if and (hasKey $comp "config") (not (kindIs "invalid" $comp.config)) -}}
    {{- if not (kindIs "map" $comp.config) -}}
      {{- fail (printf "role %s: %s.config must be a map" $roleId $valuesKey) -}}
    {{- end -}}
    {{- if gt (len $comp.config) 0 -}}
      {{- fail (printf "role %s: %s.config cannot be non-empty when the role resolves to external configuration (%s)" $roleId $valuesKey $extPath) -}}
    {{- end -}}
  {{- end -}}
  {{- toYaml (dict
    "roleId" $roleId
    "valuesKey" $valuesKey
    "source" "external"
    "hasOverride" false
    "reference" (dict "namespace" $namespace "kind" $extKind "name" $extName "key" $extKey)
    "ports" (dict "http" 3100 "grpc" 9095 "memberlist" 7946)
  ) -}}
{{- else -}}
  {{- /* Generated source metadata */ -}}
  {{- $storage := index $ctx.Values "configStorage" | default dict -}}
  {{- if not (kindIs "map" $storage) -}}
    {{- fail (printf "role %s: configStorage must be a map" $roleId) -}}
  {{- end -}}
  {{- $kind := "ConfigMap" -}}
  {{- if and (hasKey $storage "kind") (not (kindIs "invalid" $storage.kind)) (ne (toString $storage.kind) "") -}}
    {{- $kind = $storage.kind -}}
  {{- end -}}
  {{- if not (and (kindIs "string" $kind) (has $kind (list "ConfigMap" "Secret"))) -}}
    {{- fail (printf "role %s: configStorage.kind must be \"ConfigMap\" or \"Secret\"" $roleId) -}}
  {{- end -}}
  {{- $baseName := include "loki.name" $ctx -}}
  {{- if and (hasKey $storage "name") (not (kindIs "invalid" $storage.name)) -}}
    {{- if not (kindIs "string" $storage.name) -}}
      {{- fail (printf "role %s: configStorage.name must be a literal string" $roleId) -}}
    {{- end -}}
    {{- if gt (len $storage.name) 0 -}}
      {{- if contains "{{" $storage.name -}}
        {{- fail (printf "role %s: configStorage.name must be a literal name, not a template expression" $roleId) -}}
      {{- end -}}
      {{- $baseName = $storage.name -}}
    {{- end -}}
  {{- end -}}
  {{- $hasOverride := false -}}
  {{- $compCfg := dict -}}
  {{- if hasKey $comp "config" -}}
    {{- if kindIs "invalid" $comp.config -}}
      {{- fail (printf "role %s: unsupported null value at %s.config; application-map nulls are not supported" $roleId $valuesKey) -}}
    {{- end -}}
    {{- if not (kindIs "map" $comp.config) -}}
      {{- fail (printf "role %s: %s.config must be a map" $roleId $valuesKey) -}}
    {{- end -}}
    {{- $compCfg = $comp.config -}}
    {{- if gt (len $compCfg) 0 -}}
      {{- $hasOverride = true -}}
    {{- end -}}
  {{- end -}}
  {{- $objName := ternary (printf "%s-%s" $baseName $roleId) $baseName $hasOverride -}}
  {{- $_ := include "loki.components._validateObjectName" (dict "name" $objName "context" (printf "role %s: generated configuration object name" $roleId)) -}}

  {{- /* Shared generated ports and non-divergence check for component ports */ -}}
  {{- $ports := include "loki.components._sharedGeneratedPorts" (dict "ctx" $ctx "roleId" $roleId) | fromYaml -}}
  {{- if and (hasKey $compCfg "server") (kindIs "map" $compCfg.server) -}}
    {{- if and (hasKey $compCfg.server "http_listen_port") (not (kindIs "invalid" $compCfg.server.http_listen_port)) -}}
      {{- $compHttp := include "loki.components._parsePort" (dict "value" $compCfg.server.http_listen_port "field" (printf "%s.config.server.http_listen_port" $valuesKey) "roleId" $roleId) | int -}}
      {{- if ne $compHttp (int $ports.http) -}}
        {{- fail (printf "role %s: %s.config.server.http_listen_port (%d) cannot diverge from shared generated HTTP port (%d)" $roleId $valuesKey $compHttp (int $ports.http)) -}}
      {{- end -}}
    {{- end -}}
    {{- if and (hasKey $compCfg.server "grpc_listen_port") (not (kindIs "invalid" $compCfg.server.grpc_listen_port)) -}}
      {{- $compGrpc := include "loki.components._parsePort" (dict "value" $compCfg.server.grpc_listen_port "field" (printf "%s.config.server.grpc_listen_port" $valuesKey) "roleId" $roleId) | int -}}
      {{- if ne $compGrpc (int $ports.grpc) -}}
        {{- fail (printf "role %s: %s.config.server.grpc_listen_port (%d) cannot diverge from shared generated gRPC port (%d)" $roleId $valuesKey $compGrpc (int $ports.grpc)) -}}
      {{- end -}}
    {{- end -}}
  {{- end -}}
  {{- if and (hasKey $compCfg "memberlist") (kindIs "map" $compCfg.memberlist) -}}
    {{- if and (hasKey $compCfg.memberlist "bind_port") (not (kindIs "invalid" $compCfg.memberlist.bind_port)) -}}
      {{- $compMl := include "loki.components._parsePort" (dict "value" $compCfg.memberlist.bind_port "field" (printf "%s.config.memberlist.bind_port" $valuesKey) "roleId" $roleId) | int -}}
      {{- if ne $compMl (int $ports.memberlist) -}}
        {{- fail (printf "role %s: %s.config.memberlist.bind_port (%d) cannot diverge from shared generated memberlist port (%d)" $roleId $valuesKey $compMl (int $ports.memberlist)) -}}
      {{- end -}}
    {{- end -}}
  {{- end -}}

  {{- toYaml (dict
    "roleId" $roleId
    "valuesKey" $valuesKey
    "source" "generated"
    "hasOverride" $hasOverride
    "reference" (dict "namespace" $namespace "kind" $kind "name" $objName "key" "config.yaml")
    "ports" $ports
  ) -}}
{{- end -}}
{{- end -}}

{{/*
Source-aware destination port helpers for Services, probes, routes, gateway, and pods.
Inactive/disabled roles return standard fallback ports (3100/9095/7946) without
inspecting disabled component overrides or unused shared application config.
*/}}
{{- define "loki.components.ports" -}}
{{- if eq (include "loki.components.isActive" .) "true" -}}
  {{- $meta := include "loki.components.sourceMeta" . | fromYaml -}}
  {{- toYaml $meta.ports -}}
{{- else -}}
  {{- toYaml (dict "http" 3100 "grpc" 9095 "memberlist" 7946) -}}
{{- end -}}
{{- end -}}

{{- define "loki.components.httpPort" -}}
{{- $ports := include "loki.components.ports" . | fromYaml -}}
{{- int $ports.http -}}
{{- end -}}

{{- define "loki.components.grpcPort" -}}
{{- $ports := include "loki.components.ports" . | fromYaml -}}
{{- int $ports.grpc -}}
{{- end -}}

{{- define "loki.components.memberlistPort" -}}
{{- $ports := include "loki.components.ports" . | fromYaml -}}
{{- int $ports.memberlist -}}
{{- end -}}

{{/*
Compute the advertised Service port for the headless memberlist Service.
Uses the shared generated bind port when an active generated memberlist role exists,
otherwise the external constant (7946).
*/}}
{{- define "loki.components.memberlistServicePort" -}}
{{- $ctx := . -}}
{{- $roles := (include "loki.components.activeRoles" $ctx | fromYaml).roles -}}
{{- $port := 7946 -}}
{{- $found := false -}}
{{- range $roles -}}
  {{- if and (not $found) .memberlist -}}
    {{- $meta := include "loki.components.sourceMeta" (dict "ctx" $ctx "descriptor" .) | fromYaml -}}
    {{- if eq $meta.source "generated" -}}
      {{- $port = int $meta.ports.memberlist -}}
      {{- $found = true -}}
    {{- end -}}
  {{- end -}}
{{- end -}}
{{- $port -}}
{{- end -}}
