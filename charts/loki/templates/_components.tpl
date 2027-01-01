{{/*
Canonical Loki process component registry and source metadata helpers.
*/}}

{{- define "loki.components.registry" -}}
roles:
  - { valuesKey: singleBinary, roleId: single-binary, target: all, mode: Monolithic, enablement: default-true, uiEligible: true }
  - { valuesKey: read, roleId: read, target: read, mode: SimpleScalable, enablement: default-true, uiEligible: true }
  - { valuesKey: write, roleId: write, target: write, mode: SimpleScalable, enablement: default-true, uiEligible: false }
  - { valuesKey: backend, roleId: backend, target: backend, mode: SimpleScalable, enablement: default-true, uiEligible: false }
  - { valuesKey: ingester, roleId: ingester, target: ingester, mode: Distributed, enablement: default-true, uiEligible: false }
  - { valuesKey: distributor, roleId: distributor, target: distributor, mode: Distributed, enablement: default-true, uiEligible: false }
  - { valuesKey: querier, roleId: querier, target: querier, mode: Distributed, enablement: default-true, uiEligible: true }
  - { valuesKey: queryFrontend, roleId: query-frontend, target: query-frontend, mode: Distributed, enablement: default-true, uiEligible: true }
  - { valuesKey: queryScheduler, roleId: query-scheduler, target: query-scheduler, mode: Distributed, enablement: default-true, uiEligible: false }
  - { valuesKey: indexGateway, roleId: index-gateway, target: index-gateway, mode: Distributed, enablement: default-true, uiEligible: false }
  - { valuesKey: compactor, roleId: compactor, target: compactor, mode: Distributed, enablement: default-true, uiEligible: false }
  - { valuesKey: ruler, roleId: ruler, target: ruler, mode: Distributed, enablement: default-true, uiEligible: false }
  - { valuesKey: rulerQuerier, roleId: ruler-querier, target: querier, mode: DedicatedRuler, enablement: default-true, uiEligible: false }
  - { valuesKey: rulerQueryFrontend, roleId: ruler-query-frontend, target: query-frontend, mode: DedicatedRuler, enablement: default-true, uiEligible: false }
  - { valuesKey: rulerQueryScheduler, roleId: ruler-query-scheduler, target: query-scheduler, mode: DedicatedRuler, enablement: default-true, uiEligible: false }
  - { valuesKey: bloomBuilder, roleId: bloom-builder, target: bloom-builder, mode: Distributed, enablement: opt-in-false, uiEligible: false }
  - { valuesKey: bloomGateway, roleId: bloom-gateway, target: bloom-gateway, mode: Distributed, enablement: opt-in-false, uiEligible: false }
  - { valuesKey: bloomPlanner, roleId: bloom-planner, target: bloom-planner, mode: Distributed, enablement: opt-in-false, uiEligible: false }
  - { valuesKey: patternIngester, roleId: pattern-ingester, target: pattern-ingester, mode: Distributed, enablement: opt-in-false, uiEligible: false }
  - { valuesKey: dataobjBuilder, roleId: dataobj-builder, target: dataobj-builder, mode: Distributed, enablement: opt-in-false, uiEligible: false }
  - { valuesKey: dataobjCompactionPlanner, roleId: dataobj-compaction-planner, target: dataobj-compaction-planner, mode: Distributed, enablement: opt-in-false, uiEligible: false }
  - { valuesKey: dataobjCompactionWorker, roleId: dataobj-compaction-worker, target: dataobj-compaction-worker, mode: Distributed, enablement: opt-in-false, uiEligible: false }
  - { valuesKey: loglineIndexBuilder, roleId: logline-index-builder, target: logline-index-builder, mode: Distributed, enablement: opt-in-false, uiEligible: false }
  - { valuesKey: loglineScheduler, roleId: logline-scheduler, target: logline-scheduler, mode: Distributed, enablement: opt-in-false, uiEligible: false }
  - { valuesKey: loglineCompactor, roleId: logline-compactor, target: logline-compactor, mode: Distributed, enablement: opt-in-false, uiEligible: false }
  - { valuesKey: overridesExporter, roleId: overrides-exporter, target: overrides-exporter, mode: Distributed, enablement: opt-in-false, uiEligible: false }
  - { valuesKey: tableManager, roleId: table-manager, target: table-manager, mode: OptInAny, enablement: opt-in-false, uiEligible: false }
{{- end -}}

{{- define "loki.components.descriptor" -}}
{{- $roleId := "" -}}
{{- if kindIs "string" . -}}{{- $roleId = . -}}{{- else -}}{{- $roleId = .roleId | default "" -}}{{- end -}}
{{- $found := dict -}}
{{- range (include "loki.components.registry" . | fromYaml).roles -}}
  {{- if eq .roleId $roleId -}}{{- $found = . -}}{{- end -}}
{{- end -}}
{{- if not $found -}}{{- fail (printf "unknown Loki component roleId %q" $roleId) -}}{{- end -}}
{{- toYaml $found -}}
{{- end -}}

{{- define "loki.components.modeIsMonolithic" -}}
{{- if has (.Values.deploymentMode | default "") (list "SingleBinary" "Monolithic" "SingleBinary<->SimpleScalable" "Monolithic<->SimpleScalable") -}}true{{- end -}}
{{- end -}}

{{- define "loki.components.modeIsScalable" -}}
{{- if has (.Values.deploymentMode | default "") (list "SimpleScalable" "SingleBinary<->SimpleScalable" "Monolithic<->SimpleScalable" "SimpleScalable<->Distributed") -}}true{{- end -}}
{{- end -}}

{{- define "loki.components.modeIsDistributed" -}}
{{- if has (.Values.deploymentMode | default "") (list "Distributed" "SimpleScalable<->Distributed") -}}true{{- end -}}
{{- end -}}

{{- define "loki.components.dedicatedRulerEnabled" -}}
{{- if eq (include "loki.components.modeIsDistributed" .) "true" -}}
  {{- $ruler := index .Values "ruler" | default dict -}}
  {{- $rulerEnabled := kindIs "bool" $ruler.enabled | ternary $ruler.enabled true -}}
  {{- if and $rulerEnabled $ruler.remoteEvaluationDedicatedQueryPath -}}true{{- end -}}
{{- end -}}
{{- end -}}

{{- define "loki.components.isActive" -}}
{{- $ctx := .ctx -}}
{{- $desc := .descriptor -}}
{{- if not $desc -}}{{- $desc = include "loki.components.descriptor" .roleId | fromYaml -}}{{- end -}}
{{- $modeMatch := false -}}
{{- if eq $desc.mode "Monolithic" -}}{{- $modeMatch = eq (include "loki.components.modeIsMonolithic" $ctx) "true" -}}
{{- else if eq $desc.mode "SimpleScalable" -}}{{- $modeMatch = eq (include "loki.components.modeIsScalable" $ctx) "true" -}}
{{- else if eq $desc.mode "Distributed" -}}{{- $modeMatch = eq (include "loki.components.modeIsDistributed" $ctx) "true" -}}
{{- else if eq $desc.mode "DedicatedRuler" -}}{{- $modeMatch = eq (include "loki.components.dedicatedRulerEnabled" $ctx) "true" -}}
{{- else if eq $desc.mode "OptInAny" -}}{{- $modeMatch = true -}}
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

{{- define "loki.components.activeRoles" -}}
{{- $ctx := . -}}
{{- $active := list -}}
{{- range (include "loki.components.registry" $ctx | fromYaml).roles -}}
  {{- if eq (include "loki.components.isActive" (dict "ctx" $ctx "descriptor" .)) "true" -}}
    {{- $active = append $active . -}}
  {{- end -}}
{{- end -}}
{{- toYaml (dict "roles" $active) -}}
{{- end -}}

{{/* Derive ,ui target from effective ui.enabled (config, extraConfig, component.config, component.extraConfig) on eligible roles. */}}
{{- define "loki.components.executableTarget" -}}
{{- $ctx := .ctx -}}
{{- $desc := .descriptor -}}
{{- if not $desc -}}{{- $desc = include "loki.components.descriptor" .roleId | fromYaml -}}{{- end -}}
{{- $uiEnabled := false -}}
{{- if $desc.uiEligible -}}
  {{- $rendered := .rendered -}}
  {{- if and $rendered (eq ($rendered.source | default "") "generated") $rendered.fileBytes -}}
    {{- $uiEnabled = dig "ui" "enabled" false (fromYaml $rendered.fileBytes) -}}
  {{- else -}}
    {{- $comp := index $ctx.Values $desc.valuesKey | default dict -}}
    {{- $uiEnabled = dig "ui" "enabled" false ($ctx.Values.config | default dict) -}}
    {{- if and (kindIs "map" $comp.config) (hasKey $comp.config "ui") (kindIs "map" $comp.config.ui) (hasKey $comp.config.ui "enabled") -}}
      {{- $uiEnabled = $comp.config.ui.enabled -}}
    {{- end -}}
  {{- end -}}
{{- end -}}
{{- if and $desc.uiEligible $uiEnabled -}}
  {{- printf "%s,ui" $desc.target -}}
{{- else -}}
  {{- $desc.target -}}
{{- end -}}
{{- end -}}

{{/* Resolve source (generated vs external) and object reference for a role. */}}
{{- define "loki.components.sourceMeta" -}}
{{- $ctx := .ctx -}}
{{- $desc := .descriptor -}}
{{- if not $desc -}}{{- $desc = include "loki.components.descriptor" .roleId | fromYaml -}}{{- end -}}
{{- $comp := index $ctx.Values $desc.valuesKey | default dict -}}
{{- $namespace := include "loki.namespace" $ctx -}}

{{- $extRef := dict -}}
{{- $source := "generated" -}}
{{- if and (hasKey $comp "existingConfig") (not (kindIs "invalid" $comp.existingConfig)) -}}
  {{- $source = "external" -}}
  {{- $extRef = $comp.existingConfig -}}
{{- else if and (hasKey $ctx.Values "existingConfig") (not (kindIs "invalid" $ctx.Values.existingConfig)) -}}
  {{- $source = "external" -}}
  {{- $extRef = $ctx.Values.existingConfig -}}
{{- end -}}

{{- if eq $source "external" -}}
  {{- if or (not (kindIs "map" $extRef)) (not $extRef.kind) (not $extRef.name) (not $extRef.key) -}}
    {{- fail (printf "role %s: existingConfig must set kind, name, and key" $desc.roleId) -}}
  {{- end -}}
  {{- if or (and (kindIs "map" $comp.config) (gt (len $comp.config) 0)) (not (empty ($comp.extraConfig | default ""))) -}}
    {{- fail (printf "role %s: %s.config/%s.extraConfig cannot be non-empty when using existingConfig" $desc.roleId $desc.valuesKey $desc.valuesKey) -}}
  {{- end -}}
  {{- toYaml (dict
    "roleId" $desc.roleId
    "valuesKey" $desc.valuesKey
    "source" "external"
    "hasOverride" false
    "reference" (dict "namespace" $namespace "kind" $extRef.kind "name" $extRef.name "key" $extRef.key)
  ) -}}
{{- else -}}
  {{- $storage := index $ctx.Values "configStorage" | default dict -}}
  {{- $kind := $storage.kind | default "ConfigMap" -}}
  {{- $baseName := ($storage.name | default "") | default (include "loki.name" $ctx) -}}
  {{- $hasOverride := or (and (kindIs "map" $comp.config) (gt (len $comp.config) 0)) (not (empty ($comp.extraConfig | default ""))) -}}
  {{- $objName := ternary (printf "%s-%s" $baseName $desc.roleId) $baseName $hasOverride -}}
  {{- toYaml (dict
    "roleId" $desc.roleId
    "valuesKey" $desc.valuesKey
    "source" "generated"
    "hasOverride" $hasOverride
    "reference" (dict "namespace" $namespace "kind" $kind "name" $objName "key" "config.yaml")
  ) -}}
{{- end -}}
{{- end -}}
