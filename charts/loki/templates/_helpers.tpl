{{/*
Enforce valid label value.
See https://kubernetes.io/docs/concepts/overview/working-with-objects/labels/#syntax-and-character-set
*/}}
{{- define "loki.validLabelValue" -}}
{{- (regexReplaceAllLiteral "[^a-zA-Z0-9._-]" . "-") | trunc 63 | trimSuffix "-" | trimSuffix "_" | trimSuffix "." }}
{{- end }}

{{/*
Safely convert a value to int with fallback.

Accepts int, float64 (e.g. 15.0), or numeric strings (e.g. "15").
Falls back to default for invalid values (e.g. "abc", nil).

Usage:
  {{ include "loki.safeInt" (dict "value" $v "default" 30) }}

Args:
  value: input value to convert
  default: fallback integer if value is invalid
*/}}
{{- define "loki.safeInt" -}}
{{- $v := index . "value" -}}
{{- $default := index . "default" -}}

{{- if or
  (kindIs "int" $v)
  (kindIs "float64" $v)
  (and (kindIs "string" $v) (eq (toString (toString $v | int)) $v))
}}
  {{- toString $v | int -}}
{{- else -}}
  {{- $default -}}
{{- end -}}
{{- end -}}

{{/*
Expand the name of the chart.
*/}}
{{- define "loki.name" -}}
{{- $name := .Chart.Name }}
{{- if .Values.nameOverride }}
{{- $name = (tpl .Values.nameOverride $) }}
{{- end }}
{{- $name | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Allow the release namespace to be overridden for multi-namespace deployments in combined charts
*/}}
{{- define "loki.namespace" -}}
  {{- if .Values.namespaceOverride -}}
    {{- .Values.namespaceOverride -}}
  {{- else -}}
    {{- .Release.Namespace -}}
  {{- end -}}
{{- end -}}

{{/*
Resource workload name template
Params:
  ctx = . context
  componentValues = component values
  component = component name (optional)
  rolloutZoneName = rollout zone name (optional)
  suffix = component suffix (optional)
*/}}
{{- define "loki.workloadResourceName" -}}
{{- (tpl (.componentValues.fullnameOverride | default "") .ctx) | default (include "loki.resourceName" .) }}
{{- end -}}

{{/*
Resource name template
Params:
  ctx = . context
  component = component name (optional)
  rolloutZoneName = rollout zone name (optional)
  suffix = component suffix (optional)
*/}}
{{- define "loki.resourceName" -}}
{{- $resourceName := include "loki.fullname" .ctx -}}
{{- if .component -}}{{- $resourceName = printf "%s-%s" $resourceName .component -}}{{- end -}}
{{- if and (not .component) .rolloutZoneName -}}{{- printf "Component name cannot be empty if rolloutZoneName (%s) is set" .rolloutZoneName | fail -}}{{- end -}}
{{- if .rolloutZoneName -}}{{- $resourceName = printf "%s-%s" $resourceName .rolloutZoneName -}}{{- end -}}
{{- if .suffix -}}{{- $resourceName = printf "%s-%s" $resourceName .suffix -}}{{- end -}}
{{- $resourceName | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Return if deployment mode is simple scalable
*/}}
{{- define "loki.deployment.isScalable" -}}
  {{- eq (include "loki.components.modeIsScalable" .) "true" }}
{{- end -}}

{{/*
Return if deployment mode is single binary
*/}}
{{- define "loki.deployment.isMonolithic" -}}
  {{- eq (include "loki.components.modeIsMonolithic" .) "true" }}
{{- end -}}

{{/*
Return if deployment mode is distributed
*/}}
{{- define "loki.deployment.isDistributed" -}}
  {{- eq (include "loki.components.modeIsDistributed" .) "true" }}
{{- end -}}


{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "loki.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := include "loki.name" . }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "loki.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "loki.labels" -}}
helm.sh/chart: {{ include "loki.chart" . }}
{{ include "loki.selectorLabels" . }}
{{- if or (.Chart.AppVersion) (.Values.loki.image.tag) }}
app.kubernetes.io/version: {{ include "loki.validLabelValue" (.Values.loki.image.tag | default .Chart.AppVersion) | quote }}
{{- end }}
{{- if .Values.commonLabels }}
{{ .Values.commonLabels | toYaml }}
{{- end }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "loki.selectorLabels" -}}
app.kubernetes.io/name: {{ include "loki.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use.

Input parameters:
  ctx = root context for looking up values
  component = component name
  target = target context
*/}}
{{- define "loki.serviceAccountName" -}}
{{- if .component.serviceAccount.name }}
  {{- tpl .component.serviceAccount.name .ctx }}
{{- else if .component.serviceAccount.create -}}
  {{- include "loki.resourceName" (dict "ctx" .ctx "component" .target) }}
{{- else if .ctx.Values.serviceAccount.name }}
  {{- tpl .ctx.Values.serviceAccount.name .ctx }}
{{- else if .ctx.Values.serviceAccount.create -}}
  {{- include "loki.fullname" .ctx }}
{{- else -}}
  {{- "default" }}
{{- end -}}
{{- end -}}

{{/*
Base template for building docker image reference
Always prepends the registry when one is configured (global or service-level).
It also respects `.digest` as well as `.sha` (deprecated).

Parameters:
  ctx = . root context
  component = component name (optional)
  defaultVersion = default version to use if tag is not defined (optional)
  default = default image config to use if component config is not defined (optional)
*/}}
{{- define "loki.image" -}}
{{- $ctx := .ctx -}}
{{- $component := .component | default .service | default dict -}}
{{- $defaultVersion := .defaultVersion -}}
{{- $default := .default | default dict -}}
{{- $global := dict -}}
{{- if $ctx -}}
{{- $global = $ctx.Values.global | default dict -}}
{{- else -}}
{{- $global = .global | default dict -}}
{{- end -}}

{{- /* Resolve image source values with clear precedence. */ -}}
{{- $registry := coalesce $global.imageRegistry $global.image.registry $global.registry $component.registry $default.registry "" -}}
{{- $repository := coalesce $component.repository $default.repository "" -}}

{{- /* Prefer digest over tag, and support deprecated sha fallback. */ -}}
{{- $sha := coalesce $component.sha $default.sha "" -}}
{{- $shaRef := ternary (printf "@sha256:%s" $sha) "" (not (empty $sha)) -}}
{{- $digest := coalesce $component.digest $default.digest "" -}}
{{- $digestRef := ternary (printf "@%s" $digest) $shaRef (not (empty $digest)) -}}
{{- $tagRef := printf ":%s" (coalesce $component.tag $default.tag $defaultVersion | toString) -}}
{{- $ref := ternary $tagRef $digestRef (empty $digestRef) -}}

{{- $prefix := "" -}}
{{- if $registry -}}
{{- $prefix = printf "%s/" $registry -}}
{{- end -}}

{{- printf "%s%s%s" $prefix $repository $ref -}}
{{- end -}}

{{/* Return "true" when the ruler evaluates rules through its own ruler-query-frontend, ruler-query-scheduler and ruler-querier */}}
{{- define "loki.ruler.dedicatedQueryPathEnabled" -}}
{{- eq (include "loki.components.dedicatedRulerEnabled" .) "true" -}}
{{- end }}

{{- define "loki.memcached.suffix" -}}
{{- $suffix := default "" . -}}
{{ if ne $suffix "" }}-{{ $suffix }}{{ end }}
{{- end }}

{{/* Allow KubeVersion to be overridden. */}}
{{- define "loki.kubeVersion" -}}
  {{- default .Capabilities.KubeVersion.Version .Values.kubeVersionOverride -}}
{{- end -}}

{{/*
Generate list of ingress service paths based on deployment type
*/}}
{{- define "loki.ingress.servicePaths" -}}
{{- if (eq (include "loki.deployment.isMonolithic" .) "true") -}}
{{- include "loki.ingress.monolithicServicePaths" . }}
{{- else if (eq (include "loki.deployment.isDistributed" .) "true") -}}
{{- include "loki.ingress.distributedServicePaths" . }}
{{- else if (eq (include "loki.deployment.isScalable" .) "true") -}}
{{- include "loki.ingress.scalableServicePaths" . }}
{{- end -}}
{{- end -}}

{{/*
Ingress service paths for distributed deployment
*/}}
{{- define "loki.ingress.distributedServicePaths" -}}
{{- $distributorServiceName := include "loki.resourceName" (dict "ctx" . "component" "distributor") }}
{{- include "loki.ingress.servicePath" (dict "ctx" . "roleId" "distributor" "serviceName" $distributorServiceName "paths" .Values.ingress.paths.distributor )}}
{{- $queryFrontendServiceName := include "loki.resourceName" (dict "ctx" . "component" "query-frontend") }}
{{- include "loki.ingress.servicePath" (dict "ctx" . "roleId" "query-frontend" "serviceName" $queryFrontendServiceName "paths" .Values.ingress.paths.queryFrontend )}}
{{- $rulerServiceName := include "loki.resourceName" (dict "ctx" . "component" "ruler") }}
{{- include "loki.ingress.servicePath" (dict "ctx" . "roleId" "ruler" "serviceName" $rulerServiceName "paths" .Values.ingress.paths.ruler)}}
{{- $compactorServiceName := include "loki.resourceName" (dict "ctx" . "component" "compactor") }}
{{- include "loki.ingress.servicePath" (dict "ctx" . "roleId" "compactor" "serviceName" $compactorServiceName "paths" .Values.ingress.paths.compactor)}}
{{- end -}}

{{/*
Ingress service paths for simple scalable deployment when backend components were part of read component.
*/}}
{{- define "loki.ingress.scalableServicePaths" -}}
{{- $readServiceName := include "loki.resourceName" (dict "ctx" . "component" "read") }}
{{- include "loki.ingress.servicePath" (dict "ctx" . "roleId" "read" "serviceName" $readServiceName "paths" .Values.ingress.paths.queryFrontend )}}
{{- $writeServiceName := include "loki.resourceName" (dict "ctx" . "component" "write") }}
{{- include "loki.ingress.servicePath" (dict "ctx" . "roleId" "write" "serviceName" $writeServiceName "paths" .Values.ingress.paths.distributor )}}
{{- $backendServiceName := include "loki.resourceName" (dict "ctx" . "component" "backend") }}
{{- include "loki.ingress.servicePath" (dict "ctx" . "roleId" "backend" "serviceName" $backendServiceName "paths" .Values.ingress.paths.ruler )}}
{{- include "loki.ingress.servicePath" (dict "ctx" . "roleId" "backend" "serviceName" $backendServiceName "paths" .Values.ingress.paths.compactor )}}
{{- end -}}

{{/*
Ingress service paths for single binary deployment
*/}}
{{- define "loki.ingress.monolithicServicePaths" -}}
{{- $serviceName := include "loki.fullname" . }}
{{- include "loki.ingress.servicePath" (dict "ctx" . "roleId" "single-binary" "serviceName" $serviceName "paths" .Values.ingress.paths.distributor )}}
{{- include "loki.ingress.servicePath" (dict "ctx" . "roleId" "single-binary" "serviceName" $serviceName "paths" .Values.ingress.paths.queryFrontend )}}
{{- include "loki.ingress.servicePath" (dict "ctx" . "roleId" "single-binary" "serviceName" $serviceName "paths" .Values.ingress.paths.ruler )}}
{{- include "loki.ingress.servicePath" (dict "ctx" . "roleId" "single-binary" "serviceName" $serviceName "paths" .Values.ingress.paths.compactor )}}
{{- end -}}

{{/*
Ingress service path helper function
Params:
  ctx = . context
  roleId = destination roleId
  serviceName = fully qualified k8s service name
  paths = list of url paths to allow ingress for
*/}}
{{- define "loki.ingress.servicePath" -}}
{{- $port := include "loki.components.httpPort" (dict "ctx" $.ctx "roleId" $.roleId) -}}
{{- range .paths }}
- path: {{ . }}
  pathType: Prefix
  backend:
    service:
      name: {{ $.serviceName }}
      port:
        number: {{ $port }}
{{- end -}}
{{- end -}}

{{/* Configure the correct name for the memberlist service */}}
{{- define "loki.memberlist" -}}
{{- if .Values.memberlist.service.name }}
{{- tpl .Values.memberlist.service.name . }}
{{- else }}
{{- include "loki.fullname" . }}-memberlist
{{- end -}}
{{- end -}}

{{/* Configure the correct name for the runtime config */}}
{{- define "loki.runtime.name" -}}
{{- include "loki.fullname" . }}-runtime
{{- end -}}

{{/* Determine the public host for the Loki cluster */}}
{{- define "loki.host" -}}
{{- $isMonolithic := eq (include "loki.deployment.isMonolithic" .) "true" -}}
{{- $url := printf "%s.%s.svc.%s.:%s" (include "loki.resourceName" (dict "ctx" . "component" "gateway")) (include "loki.namespace" .) .Values.global.clusterDomain (.Values.gateway.service.port | toString)  }}
{{- if and $isMonolithic (not .Values.gateway.enabled)  }}
  {{- $url = printf "%s.%s.svc.%s.:%s" (include "loki.fullname" .) (include "loki.namespace" .) .Values.global.clusterDomain (include "loki.components.httpPort" (dict "ctx" . "roleId" "single-binary")) }}
{{- end }}
{{- printf "%s" $url -}}
{{- end -}}

{{/* Determine the public endpoint for the Loki cluster */}}
{{- define "loki.address" -}}
{{- printf "http://%s" (include "loki.host" . ) -}}
{{- end -}}

{{/* Snippet for the nginx file used by gateway */}}
{{- define "loki.nginxFile" -}}
worker_processes  5;  ## Default: 1
error_log  /dev/stderr;
pid        /tmp/nginx.pid;
worker_rlimit_nofile 8192;

events {
  worker_connections  4096;  ## Default: 1024
}

http {
  client_body_temp_path /tmp/client_temp;
  proxy_temp_path       /tmp/proxy_temp_path;
  fastcgi_temp_path     /tmp/fastcgi_temp;
  uwsgi_temp_path       /tmp/uwsgi_temp;
  scgi_temp_path        /tmp/scgi_temp;

  client_max_body_size  {{ .Values.gateway.nginxConfig.clientMaxBodySize }};

  proxy_read_timeout    600; ## 10 minutes
  proxy_send_timeout    600;
  proxy_connect_timeout 600;

  proxy_http_version    1.1;

  default_type application/octet-stream;
  log_format   {{ .Values.gateway.nginxConfig.logFormat }}

  {{- if .Values.gateway.metrics.enabled }}
  # Exclude specific requests from logging
  map $request_uri $track {
    default 1;
    ~^/$ 0;
    ~^/health 0;
    ~^/metrics 0;
  }

  # simple_upstream preset
  log_format access_log_exporter '$http_host\t$request_method\t$status\t$request_completion\t$request_time\t$request_length\t$bytes_sent\t$upstream_addr\t$upstream_connect_time\t$upstream_header_time\t$upstream_response_time\t$request_uri';
  access_log syslog:server=127.0.0.1:8514,nohostname access_log_exporter if=$track;
  {{- end }}
  {{- if .Values.gateway.verboseLogging }}
  access_log   /dev/stderr  main;
  {{- else }}

  map $status $loggable {
    ~^[23]  0;
    default 1;
  }
  access_log   /dev/stderr  main  if=$loggable;
  {{- end }}

  sendfile     on;
  tcp_nopush   on;
  {{- if .Values.gateway.nginxConfig.resolver }}
  resolver {{ .Values.gateway.nginxConfig.resolver }};
  {{- else }}
  resolver {{ .Values.global.dnsService }}.{{ .Values.global.dnsNamespace }}.svc.{{ .Values.global.clusterDomain }}.;
  {{- end }}

  {{- with .Values.gateway.nginxConfig.httpSnippet }}
  {{- tpl . $ | nindent 2 }}
  {{- end }}

  # if the X-Query-Tags header is empty, set a noop= without a value as empty values are not logged
  map $http_x_query_tags $query_tags {
    ""        "noop=";            # When header is empty, set noop=
    default   $http_x_query_tags; # Otherwise, preserve the original value
  }

  {{- $adminUsername := include "loki.gatewayAdminUsername" . }}
  {{- /* NGINX matches map string keys case-insensitively, so the admin is matched by an anchored, case-sensitive regex. */}}
  {{- /* \z instead of $, because NGINX lets $ also match before a trailing newline. */}}
  {{- $adminUsernameRegex := printf "~^%s\\z" (regexQuoteMeta $adminUsername) }}

  # X-Scope-OrgID for gateway.nginxConfig.locationSnippet. With loki.tenants, each Basic Auth user
  # is mapped to its tenant and the gateway admin may choose the tenant itself.
  map $remote_user $loki_gateway_orgid {
    default {{ ternary "$remote_user" "$http_x_scope_orgid" (not (empty .Values.gateway.tenants)) }};
    {{- if $adminUsername }}
    {{ quote $adminUsernameRegex }} $http_x_scope_orgid;
    {{- end }}
  }
  {{- if $adminUsername }}

  # Only the gateway admin may use /ui, and the gateway admin may use nothing else.
  map $remote_user $loki_gateway_admin {
    default 0;
    {{ quote $adminUsernameRegex }} 1;
  }
  map "$loki_gateway_admin:$uri" $loki_gateway_forbidden {
    default    0;
    "~^1:/ui/"  0;
    "~^1:"      1;
    "~^0:/ui/"  1;
  }
  {{- end }}

  server {
    {{- if .Values.gateway.nginxConfig.ssl }}
    listen             {{ .Values.gateway.containerPort }} ssl;
    {{- if .Values.gateway.nginxConfig.enableIPv6 }}
    listen             [::]:{{ .Values.gateway.containerPort }} ssl;
    {{- end }}
    {{- else }}
    listen             {{ .Values.gateway.containerPort }};
    {{- if .Values.gateway.nginxConfig.enableIPv6 }}
    listen             [::]:{{ .Values.gateway.containerPort }};
    {{- end }}
    {{- end }}

    {{- if .Values.gateway.basicAuth.enabled }}
    auth_basic           "Loki";
    auth_basic_user_file /etc/nginx/secrets/.htpasswd;
    {{- end }}
    {{- if $adminUsername }}

    # $remote_user is not verified before the access phase, so forbidden requests are redirected
    # to a location that answers 403 only after Basic Auth succeeded. Unauthenticated requests
    # still get the Basic Auth challenge.
    if ($loki_gateway_forbidden) {
      rewrite ^ /loki-gateway-forbidden last;
    }

    location = /loki-gateway-forbidden {
      internal;
      try_files /loki-gateway-forbidden =403;
    }
    {{- end }}

    location = / {
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      return 200 'OK';
      auth_basic off;
    }

    location = /livez {
      access_log off;
      return 200 'OK';
      auth_basic off;
    }

    location = /stub_status {
      stub_status on;
      satisfy any;
      access_log off;
      allow 127.0.0.1;
      deny all;
      server_tokens on;  # expose nginx version
    }

    ########################################################
    # Configure backend targets

    {{- $namespace := include "loki.namespace" . }}
    {{- $httpSchema := .Values.gateway.nginxConfig.schema }}
    {{- $distributorUrl := "" }}
    {{- $queryFrontendUrl := "" }}
    {{- $rulerUrl := "" }}
    {{- $compactorUrl := "" }}
    {{- $querierUrl := "" }}

    {{- if eq (include "loki.deployment.isMonolithic" .) "true" }}
    {{- $monolithicHost := include "loki.fullname" . }}
    {{- $monolithicPort := "3100" }}
    {{- if eq (include "loki.components.isActive" (dict "ctx" . "roleId" "single-binary")) "true" }}
      {{- $monolithicPort = include "loki.components.httpPort" (dict "ctx" . "roleId" "single-binary") }}
    {{- end }}
    {{- $monolithicUrl := printf "%s://%s.%s.svc.%s:%s" $httpSchema $monolithicHost $namespace .Values.global.clusterDomain $monolithicPort }}
    {{- $distributorUrl = $monolithicUrl }}
    {{- $queryFrontendUrl = $monolithicUrl }}
    {{- $rulerUrl = $monolithicUrl }}
    {{- $compactorUrl = $monolithicUrl }}
    {{- $querierUrl = $monolithicUrl }}
    {{- else if eq (include "loki.deployment.isScalable" .) "true" }}
    {{- $writeUrl := .Values.gateway.nginxConfig.customWriteUrl }}
    {{- if not $writeUrl }}
      {{- $writeHost := include "loki.resourceName" (dict "ctx" . "component" "write") }}
      {{- $writePort := "3100" }}
      {{- if eq (include "loki.components.isActive" (dict "ctx" . "roleId" "write")) "true" }}
        {{- $writePort = include "loki.components.httpPort" (dict "ctx" . "roleId" "write") }}
      {{- end }}
      {{- $writeUrl = printf "%s://%s.%s.svc.%s:%s" $httpSchema $writeHost $namespace .Values.global.clusterDomain $writePort }}
    {{- end }}
    {{- $readUrl := .Values.gateway.nginxConfig.customReadUrl }}
    {{- if not $readUrl }}
      {{- $readHost := include "loki.resourceName" (dict "ctx" . "component" "read") }}
      {{- $readPort := "3100" }}
      {{- if eq (include "loki.components.isActive" (dict "ctx" . "roleId" "read")) "true" }}
        {{- $readPort = include "loki.components.httpPort" (dict "ctx" . "roleId" "read") }}
      {{- end }}
      {{- $readUrl = printf "%s://%s.%s.svc.%s:%s" $httpSchema $readHost $namespace .Values.global.clusterDomain $readPort }}
    {{- end }}
    {{- $backendUrl := .Values.gateway.nginxConfig.customBackendUrl }}
    {{- if not $backendUrl }}
      {{- $backendHost := include "loki.resourceName" (dict "ctx" . "component" "backend") }}
      {{- $backendPort := "3100" }}
      {{- if eq (include "loki.components.isActive" (dict "ctx" . "roleId" "backend")) "true" }}
        {{- $backendPort = include "loki.components.httpPort" (dict "ctx" . "roleId" "backend") }}
      {{- end }}
      {{- $backendUrl = printf "%s://%s.%s.svc.%s:%s" $httpSchema $backendHost $namespace .Values.global.clusterDomain $backendPort }}
    {{- end }}
    {{- $distributorUrl = $writeUrl }}
    {{- $queryFrontendUrl = $readUrl }}
    {{- $querierUrl = $readUrl }}
    {{- $rulerUrl = $backendUrl }}
    {{- $compactorUrl = $backendUrl }}
    {{- else }}
    {{- $distributorPort := "3100" }}
    {{- if eq (include "loki.components.isActive" (dict "ctx" . "roleId" "distributor")) "true" }}
      {{- $distributorPort = include "loki.components.httpPort" (dict "ctx" . "roleId" "distributor") }}
    {{- end }}
    {{- $queryFrontendPort := "3100" }}
    {{- if eq (include "loki.components.isActive" (dict "ctx" . "roleId" "query-frontend")) "true" }}
      {{- $queryFrontendPort = include "loki.components.httpPort" (dict "ctx" . "roleId" "query-frontend") }}
    {{- end }}
    {{- $rulerPort := "3100" }}
    {{- if eq (include "loki.components.isActive" (dict "ctx" . "roleId" "ruler")) "true" }}
      {{- $rulerPort = include "loki.components.httpPort" (dict "ctx" . "roleId" "ruler") }}
    {{- end }}
    {{- $compactorPort := "3100" }}
    {{- if eq (include "loki.components.isActive" (dict "ctx" . "roleId" "compactor")) "true" }}
      {{- $compactorPort = include "loki.components.httpPort" (dict "ctx" . "roleId" "compactor") }}
    {{- end }}
    {{- $querierPort := "3100" }}
    {{- if eq (include "loki.components.isActive" (dict "ctx" . "roleId" "querier")) "true" }}
      {{- $querierPort = include "loki.components.httpPort" (dict "ctx" . "roleId" "querier") }}
    {{- end }}
    {{- $distributorUrl = printf "%s://%s.%s.svc.%s:%s" $httpSchema (include "loki.resourceName" (dict "ctx" . "component" "distributor")) $namespace .Values.global.clusterDomain $distributorPort }}
    {{- $queryFrontendUrl = printf "%s://%s.%s.svc.%s:%s" $httpSchema (include "loki.resourceName" (dict "ctx" . "component" "query-frontend")) $namespace .Values.global.clusterDomain $queryFrontendPort }}
    {{- $rulerUrl = printf "%s://%s.%s.svc.%s:%s" $httpSchema (include "loki.resourceName" (dict "ctx" . "component" "ruler")) $namespace .Values.global.clusterDomain $rulerPort }}
    {{- $compactorUrl = printf "%s://%s.%s.svc.%s:%s" $httpSchema (include "loki.resourceName" (dict "ctx" . "component" "compactor")) $namespace .Values.global.clusterDomain $compactorPort }}
    {{- $querierUrl = printf "%s://%s.%s.svc.%s:%s" $httpSchema (include "loki.resourceName" (dict "ctx" . "component" "querier")) $namespace .Values.global.clusterDomain $querierPort }}
    {{- end -}}

    {{- /* With loki.tenants, /ui is only routed for the gateway admin because the Loki UI is not tenant-aware. */}}
    {{- if and .Values.gateway.ui.enabled (or (not .Values.gateway.tenants) $adminUsername) }}
    location ^~ /ui/ {
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      {{- if .Values.gateway.basicAuth.enabled }}
      # Loki does not need the gateway credentials, and the UI proxy would relay them to other components.
      proxy_set_header Authorization "";
      {{- end }}
      set $backend     "{{ $querierUrl }}";
      proxy_pass       $backend$request_uri;
    }
    {{- end }}

    # Distributor
    location = /api/prom/push {
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      set $backend     "{{ $distributorUrl }}";
      proxy_pass       $backend$request_uri;
    }
    location = /loki/api/v1/push {
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      set $backend     "{{ $distributorUrl }}";
      proxy_pass       $backend$request_uri;
    }
    location = /otlp/v1/logs {
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      set $backend     "{{ $distributorUrl }}";
      proxy_pass       $backend$request_uri;
    }

    # Ruler
    location = /api/prom/rules {
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      set $backend     "{{ $rulerUrl }}";
      proxy_pass       $backend$request_uri;
    }
    location ^~ /api/prom/rules/ {
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      set $backend     "{{ $rulerUrl }}";
      proxy_pass       $backend$request_uri;
    }
    location = /loki/api/v1/rules {
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      set $backend     "{{ $rulerUrl }}";
      proxy_pass       $backend$request_uri;
    }
    location ^~ /loki/api/v1/rules/ {
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      set $backend     "{{ $rulerUrl }}";
      proxy_pass       $backend$request_uri;
    }
    location = /prometheus/api/v1/alerts {
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      set $backend     "{{ $rulerUrl }}";
      proxy_pass       $backend$request_uri;
    }
    location = /prometheus/api/v1/rules {
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      set $backend     "{{ $rulerUrl }}";
      proxy_pass       $backend$request_uri;
    }

    # Compactor
    location = /loki/api/v1/delete {
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      set $backend     "{{ $compactorUrl }}";
      proxy_pass       $backend$request_uri;
    }
    location = /loki/api/v1/cache/generation_numbers {
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      set $backend     "{{ $compactorUrl }}";
      proxy_pass       $backend$request_uri;
    }

    # QueryFrontend, Querier
    location = /api/prom/tail {
      proxy_set_header Upgrade $http_upgrade;
      proxy_set_header Connection "upgrade";
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      set $backend     "{{ $queryFrontendUrl }}";
      proxy_pass       $backend$request_uri;
    }
    location = /loki/api/v1/tail {
      proxy_set_header Upgrade $http_upgrade;
      proxy_set_header Connection "upgrade";
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      set $backend     "{{ $queryFrontendUrl }}";
      proxy_pass       $backend$request_uri;
    }
    location ^~ /api/prom/ {
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      set $backend     "{{ $queryFrontendUrl }}";
      proxy_pass       $backend$request_uri;
    }
    location = /api/prom {
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      internal;        # to suppress 301
    }
    location ^~ /loki/api/v1/ {
      # pass custom headers set by Grafana as X-Query-Tags which are logged as key/value pairs in metrics.go log messages
      proxy_set_header X-Query-Tags "${query_tags},user=${http_x_grafana_user},dashboard_id=${http_x_dashboard_uid},dashboard_title=${http_x_dashboard_title},panel_id=${http_x_panel_id},panel_title=${http_x_panel_title},source_rule_uid=${http_x_rule_uid},rule_name=${http_x_rule_name},rule_folder=${http_x_rule_folder},rule_version=${http_x_rule_version},rule_source=${http_x_rule_source},rule_type=${http_x_rule_type}";
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      set $backend     "{{ $queryFrontendUrl }}";
      proxy_pass       $backend$request_uri;
    }
    location = /loki/api/v1 {
      {{- with .Values.gateway.nginxConfig.locationSnippet }}
      {{- tpl . $ | nindent 6 }}
      {{- end }}
      internal;        # to suppress 301
    }

    {{- with .Values.gateway.nginxConfig.serverSnippet }}
    {{ . | nindent 4 }}
    {{- end }}
  }
}
{{- end }}

{{/*
Resolve enableServiceLinks for a component using three-level cascade.
Accepts (dict "component" ... "ctx" .).
Returns "enableServiceLinks: <bool>" or empty string when unset at all levels.
*/}}
{{- define "loki.enableServiceLinks" -}}
{{- $component := .component -}}
{{- $ctx := .ctx -}}
{{- if (kindIs "bool" $component.enableServiceLinks) -}}
enableServiceLinks: {{ $component.enableServiceLinks }}
{{- else if (kindIs "bool" $ctx.Values.defaults.enableServiceLinks) -}}
enableServiceLinks: {{ $ctx.Values.defaults.enableServiceLinks }}
{{- else if (kindIs "bool" $ctx.Values.loki.enableServiceLinks) -}}
enableServiceLinks: {{ $ctx.Values.loki.enableServiceLinks }}
{{- end -}}
{{- end -}}

{{/* Determine compactor address based on target configuration */}}
{{- define "loki.compactorAddress" -}}
{{- $isDistributed := eq (include "loki.deployment.isDistributed" .) "true" -}}
{{- $isMonolithic := eq (include "loki.deployment.isMonolithic" .) "true" -}}
{{- $compactorAddress := include "loki.resourceName" (dict "ctx" . "component" "backend") -}}
{{- $roleId := "backend" -}}
{{- if $isMonolithic -}}
{{- $compactorAddress = include "loki.fullname" . -}}
{{- $roleId = "single-binary" -}}
{{- else if $isDistributed -}}
{{- $compactorAddress = include "loki.resourceName" (dict "ctx" . "component" "compactor") -}}
{{- $roleId = "compactor" -}}
{{- end -}}
{{- printf "%s.%s.svc.%s:%s" $compactorAddress (include "loki.namespace" .) .Values.global.clusterDomain (include "loki.components.grpcPort" (dict "ctx" . "roleId" $roleId)) }}
{{- end }}

{{/* Determine query-scheduler address */}}
{{- define "loki.querySchedulerAddress" -}}
{{- $querySchedulerAddress := ""}}
{{- $isDistributed := eq (include "loki.deployment.isDistributed" .) "true" -}}
{{- if $isDistributed -}}
{{- $querySchedulerAddress = printf "%s-headless.%s.svc.%s:%s" (include "loki.resourceName" (dict "ctx" . "component" "query-scheduler")) (include "loki.namespace" .) .Values.global.clusterDomain (include "loki.components.grpcPort" (dict "ctx" . "roleId" "query-scheduler")) -}}
{{- end -}}
{{- printf "%s" $querySchedulerAddress }}
{{- end }}

{{/* Determine querier address */}}
{{- define "loki.querierAddress" -}}
{{- $querierAddress := "" }}
{{- $isDistributed := eq (include "loki.deployment.isDistributed" .) "true" -}}
{{- if $isDistributed -}}
{{- $querierHost := include "loki.resourceName" (dict "ctx" . "component" "querier")}}
{{- $querierUrl := printf "http://%s.%s.svc.%s:%s" $querierHost (include "loki.namespace" .) .Values.global.clusterDomain (include "loki.components.httpPort" (dict "ctx" . "roleId" "querier")) }}
{{- $querierAddress = $querierUrl }}
{{- end -}}
{{- printf "%s" $querierAddress }}
{{- end }}

{{/* Determine ruler-query-scheduler address */}}
{{- define "loki.rulerQuerySchedulerAddress" -}}
{{- printf "%s-headless.%s.svc.%s:%s" (include "loki.resourceName" (dict "ctx" . "component" "ruler-query-scheduler")) (include "loki.namespace" .) .Values.global.clusterDomain (include "loki.components.grpcPort" (dict "ctx" . "roleId" "ruler-query-scheduler")) -}}
{{- end }}

{{/* Determine ruler-query-frontend address */}}
{{- define "loki.rulerQueryFrontendAddress" -}}
{{- printf "%s-headless.%s.svc.%s:%s" (include "loki.resourceName" (dict "ctx" . "component" "ruler-query-frontend")) (include "loki.namespace" .) .Values.global.clusterDomain (include "loki.components.grpcPort" (dict "ctx" . "roleId" "ruler-query-frontend")) -}}
{{- end }}

{{/* Determine index-gateway address */}}
{{- define "loki.indexGatewayAddress" -}}
{{- $idxGatewayAddress := ""}}
{{- $isDistributed := eq (include "loki.deployment.isDistributed" .) "true" -}}
{{- $isScalable := eq (include "loki.deployment.isScalable" .) "true" -}}
{{- if $isDistributed -}}
{{- $idxGatewayAddress = printf "dns+%s-headless.%s.svc.%s:%s" (include "loki.resourceName" (dict "ctx" . "component" "index-gateway")) (include "loki.namespace" .) .Values.global.clusterDomain (include "loki.components.grpcPort" (dict "ctx" . "roleId" "index-gateway")) -}}
{{- end -}}
{{- if $isScalable -}}
{{- $idxGatewayAddress = printf "dns+%s-headless.%s.svc.%s:%s" (include "loki.resourceName" (dict "ctx" . "component" "backend")) (include "loki.namespace" .) .Values.global.clusterDomain (include "loki.components.grpcPort" (dict "ctx" . "roleId" "backend")) -}}
{{- end -}}
{{- printf "%s" $idxGatewayAddress }}
{{- end }}

{{/* Determine bloom-planner address */}}
{{- define "loki.bloomPlannerAddress" -}}
{{- $bloomPlannerAddress := ""}}
{{- $isDistributed := eq (include "loki.deployment.isDistributed" .) "true" -}}
{{- $isScalable := eq (include "loki.deployment.isScalable" .) "true" -}}
{{- if $isDistributed -}}
{{- $bloomPlannerAddress = printf "%s-headless.%s.svc.%s:%s" (include "loki.resourceName" (dict "ctx" . "component" "bloom-planner")) (include "loki.namespace" .) .Values.global.clusterDomain (include "loki.components.grpcPort" (dict "ctx" . "roleId" "bloom-planner")) -}}
{{- end -}}
{{- if $isScalable -}}
{{- $bloomPlannerAddress = printf "%s-headless.%s.svc.%s:%s" (include "loki.resourceName" (dict "ctx" . "component" "backend")) (include "loki.namespace" .) .Values.global.clusterDomain (include "loki.components.grpcPort" (dict "ctx" . "roleId" "backend")) -}}
{{- end -}}
{{- printf "%s" $bloomPlannerAddress}}
{{- end }}

{{/* Determine bloom-gateway address */}}
{{- define "loki.bloomGatewayAddresses" -}}
{{- $bloomGatewayAddresses := ""}}
{{- $isDistributed := eq (include "loki.deployment.isDistributed" .) "true" -}}
{{- $isScalable := eq (include "loki.deployment.isScalable" .) "true" -}}
{{- if $isDistributed -}}
{{- $bloomGatewayAddresses = printf "dnssrvnoa+_grpc._tcp.%s-headless.%s.svc.%s" (include "loki.resourceName" (dict "ctx" . "component" "bloom-gateway")) (include "loki.namespace" .) .Values.global.clusterDomain -}}
{{- end -}}
{{- if $isScalable -}}
{{- $bloomGatewayAddresses = printf "dnssrvnoa+_grpc._tcp.%s-headless.%s.svc.%s" (include "loki.resourceName" (dict "ctx" . "component" "backend")) (include "loki.namespace" .) .Values.global.clusterDomain -}}
{{- end -}}
{{- printf "%s" $bloomGatewayAddresses}}
{{- end }}

{{/*
compute a ConfigMap or Secret checksum only based on its .data content.
This function needs to be called with a context object containing the following keys:
- ctx: the current Helm context (what '.' is at the call site)
- name: the file name of the ConfigMap or Secret
*/}}
{{- define "loki.configMapOrSecretContentHash" -}}
{{ get (include (print .ctx.Template.BasePath .name) .ctx | fromYaml) "data" | toYaml | sha256sum }}
{{- end }}

{{/*
Pod security context
*/}}
{{- define "loki.podSecurityContext" -}}
{{- toYaml .Values.loki.podSecurityContext }}
{{- end -}}

{{- define "loki.memoryToMiB" -}}
{{- $mem := . | toString -}}
{{- if hasSuffix "Ti" $mem -}}
  {{- mulf ((trimSuffix "Ti" $mem) | float64) 1048576 | int -}}
{{- else if hasSuffix "Gi" $mem -}}
  {{- mulf ((trimSuffix "Gi" $mem) | float64) 1024 | int -}}
{{- else if hasSuffix "Mi" $mem -}}
  {{- (trimSuffix "Mi" $mem) | int -}}
{{- else if hasSuffix "Ki" $mem -}}
  {{- divf ((trimSuffix "Ki" $mem) | float64) 1024 | int -}}
{{- else if hasSuffix "T" $mem -}}
  {{- mulf ((trimSuffix "T" $mem) | float64) 953674.3164 | int -}}
{{- else if hasSuffix "G" $mem -}}
  {{- mulf ((trimSuffix "G" $mem) | float64) 953.6743164 | int -}}
{{- else if hasSuffix "M" $mem -}}
  {{- mulf ((trimSuffix "M" $mem) | float64) 0.9536743164 | int -}}
{{- else -}}
  {{- divf ($mem | float64) 1048576 | int -}}
{{- end -}}
{{- end -}}

{{/*
Build the env block for a Loki component, auto-injecting GOMEMLIMIT and GOGC.

Arguments (passed as a dict):
  extraEnv  - already-concatenated extraEnv list for this component
  resources - the component's resources block (.Values.<component>.resources)
  factor    - fraction of memory limit for GOMEMLIMIT (default 0.85, 0 disables)
  gogc      - value for GOGC env var (default 80, 0 disables)

GOMEMLIMIT is not injected when the memory limit is not set, the factor is 0,
or GOMEMLIMIT is already defined in extraEnv. GOGC is not injected when gogc is
0 or GOGC is already defined in extraEnv. This lets users retain full control.

The defaults only apply when a value is unset: Sprig's `default` treats 0 as
empty, so it can't be used here without making 0 impossible to set.
*/}}
{{- define "loki.componentEnv" -}}
{{- $envList := .extraEnv | default list -}}
{{- $resources := .resources | default dict -}}
{{- $factor := 0.85 -}}
{{- if not (kindIs "invalid" .factor) -}}{{- $factor = .factor | float64 -}}{{- end -}}
{{- $gogc := 80 -}}
{{- if not (kindIs "invalid" .gogc) -}}{{- $gogc = .gogc | int -}}{{- end -}}
{{- $hasGomemlimit := false -}}
{{- $hasGogc := false -}}
{{- range $envList -}}
  {{- if eq .name "GOMEMLIMIT" -}}{{- $hasGomemlimit = true -}}{{- end -}}
  {{- if eq .name "GOGC" -}}{{- $hasGogc = true -}}{{- end -}}
{{- end -}}
{{- $memLimit := dig "limits" "memory" "" $resources -}}
{{- if and (not $hasGomemlimit) $memLimit (gt $factor 0.0) -}}
  {{- $mib := include "loki.memoryToMiB" $memLimit | int -}}
  {{- $goMemMib := mulf ($mib | float64) $factor | int -}}
  {{- $envList = append $envList (dict "name" "GOMEMLIMIT" "value" (printf "%dMiB" $goMemMib)) -}}
{{- end -}}
{{- if and (not $hasGogc) (gt $gogc 0) -}}
  {{- $envList = append $envList (dict "name" "GOGC" "value" ($gogc | toString)) -}}
{{- end -}}
env:
  {{- with $envList | uniq }}
  {{- toYaml . | nindent 2 }}
  {{- end }}
  - name: POD_IP
    valueFrom:
      fieldRef:
        fieldPath: status.podIP
{{- end -}}

{{/*
format rules dir
*/}}
{{- define "loki.rulerRulesDirName" -}}
rules-{{ . | replace "_" "-" | trimSuffix "-" | lower }}
{{- end }}

{{/*
Service accounts of the workloads that run the rules sidecar (single binary, backend or ruler,
depending on the deployment mode and their `sidecar` toggle). Returned as a comma-separated list,
empty when no rendered workload runs the sidecar.
*/}}
{{- define "loki.rulesSidecar.serviceAccounts" -}}
{{- $serviceAccounts := list -}}
{{- if .Values.sidecar.rules.enabled -}}
{{- if and (eq (include "loki.deployment.isMonolithic" .) "true") .Values.singleBinary.sidecar (ne .Values.singleBinary.enabled false) -}}
{{- $serviceAccounts = append $serviceAccounts (include "loki.serviceAccountName" (dict "ctx" . "component" .Values "target" "")) -}}
{{- end -}}
{{- if and (eq (include "loki.deployment.isScalable" .) "true") .Values.backend.sidecar (ne .Values.backend.enabled false) -}}
{{- $serviceAccounts = append $serviceAccounts (include "loki.serviceAccountName" (dict "ctx" . "component" .Values.backend "target" "backend")) -}}
{{- end -}}
{{- if and (eq (include "loki.deployment.isDistributed" .) "true") .Values.ruler.sidecar .Values.ruler.enabled -}}
{{- $serviceAccounts = append $serviceAccounts (include "loki.serviceAccountName" (dict "ctx" . "component" .Values.ruler "target" "ruler")) -}}
{{- end -}}
{{- end -}}
{{- $serviceAccounts | uniq | join "," -}}
{{- end -}}

{{/*
Core API resources ("configmaps", "secrets") read by the rules sidecar, derived from
`sidecar.rules.resource` (configmap, secret or both). Returned as a comma-separated list.
*/}}
{{- define "loki.rulesSidecar.resources" -}}
{{- $resources := list -}}
{{- if has .Values.sidecar.rules.resource (list "configmap" "both") -}}
{{- $resources = append $resources "configmaps" -}}
{{- end -}}
{{- if has .Values.sidecar.rules.resource (list "secret" "both") -}}
{{- $resources = append $resources "secrets" -}}
{{- end -}}
{{- $resources | join "," -}}
{{- end -}}

{{/*
Namespaces the rules sidecar reads from: `sidecar.rules.searchNamespace`, or the release namespace
when it is unset. "ALL" stands for every namespace. Returned as a comma-separated list.
*/}}
{{- define "loki.rulesSidecar.searchNamespaces" -}}
{{- $namespaces := list -}}
{{- range splitList "," (join "," (.Values.sidecar.rules.searchNamespace | default list)) -}}
{{- with trim . -}}
{{- $namespaces = append $namespaces . -}}
{{- end -}}
{{- end -}}
{{- $namespaces | default (list (include "loki.namespace" .)) | uniq | join "," -}}
{{- end -}}

{{/*
"true" when the rules sidecar needs a ClusterRole: it runs, searches "ALL" namespaces, and
RBAC is not restricted to namespaces (`rbac.namespaced`) or provided through `rbac.useExistingRole`.
*/}}
{{- define "loki.rulesSidecar.clusterWide" -}}
{{- if and (include "loki.rulesSidecar.serviceAccounts" .) (include "loki.rulesSidecar.resources" .) (not .Values.rbac.namespaced) (not .Values.rbac.useExistingRole) -}}
{{- has "ALL" (splitList "," (include "loki.rulesSidecar.searchNamespaces" .)) -}}
{{- end -}}
{{- end -}}

{{/*
Namespaces that get a Role (and RoleBinding) for the rules sidecar, as a comma-separated list.
Empty when no workload runs the sidecar, when a ClusterRole is used instead, or when
`rbac.useExistingRole` provides the permissions. With `rbac.namespaced`, "ALL" falls back to
the release namespace.
*/}}
{{- define "loki.rulesSidecar.roleNamespaces" -}}
{{- if and (include "loki.rulesSidecar.serviceAccounts" .) (include "loki.rulesSidecar.resources" .) (or .Values.rbac.namespaced (not .Values.rbac.useExistingRole)) (ne (include "loki.rulesSidecar.clusterWide" .) "true") -}}
{{- $namespaces := splitList "," (include "loki.rulesSidecar.searchNamespaces" .) -}}
{{- if has "ALL" $namespaces -}}
{{- $namespaces = list (include "loki.namespace" .) -}}
{{- end -}}
{{- $namespaces | join "," -}}
{{- end -}}
{{- end -}}
