# tempo-distributed

![Version: 4.3.0](https://img.shields.io/badge/Version-4.3.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 3.1.1](https://img.shields.io/badge/AppVersion-3.1.1-informational?style=flat-square)

Grafana Tempo in MicroService mode

**Homepage:** <https://grafana.com/docs/tempo/latest/>

## Maintainers

| Name | Email | Url |
| ---- | ------ | --- |
| Ilia Lazebnik | <Ilia.lazebnik@gmail.com> | <https://github.com/DrFaust92> |
| Mohammad Abubaker | <sheikhabubaker761@gmail.com> | <https://github.com/Sheikh-Abubaker> |
| Quentin Bisson | <quentin.bisson@gmail.com> | <https://github.com/QuentinBisson> |

## Source Code

* <https://github.com/grafana-community/helm-charts>
* <https://github.com/grafana/tempo>

## Requirements

Kubernetes: `^1.25.0-0`

| Repository | Name | Version |
|------------|------|---------|
| https://grafana.github.io/helm-charts | grafana-agent-operator(grafana-agent-operator) | 0.5.2 |
| oci://ghcr.io/grafana/helm-charts | rollout_operator(rollout-operator) | 0.56.0 |

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| adminApi.affinity | string | Soft node and soft zone anti-affinity | Affinity for admin-api pods. Passed through `tpl` and, thus, to be configured as string |
| adminApi.annotations | object | `{}` |  |
| adminApi.containerSecurityContext | object | `{"readOnlyRootFilesystem":true}` | The SecurityContext for admin_api containers |
| adminApi.env | list | `[]` |  |
| adminApi.extraArgs | object | `{}` |  |
| adminApi.extraContainers | list | `[]` |  |
| adminApi.extraEnvFrom | list | `[]` |  |
| adminApi.extraVolumeMounts | list | `[]` |  |
| adminApi.extraVolumes | list | `[]` |  |
| adminApi.hostAliases | list | `[]` | hostAliases to add |
| adminApi.image.pullSecrets | list | `[]` | Optional list of imagePullSecrets. Overrides `tempo.image.pullSecrets` |
| adminApi.image.registry | string | `nil` | The Docker registry for the adminApi image. Overrides `tempo.image.registry` |
| adminApi.image.repository | string | `nil` | Docker image repository for the adminApi image. Overrides `tempo.image.repository` |
| adminApi.image.tag | string | `nil` | Docker image tag for the adminApi image. Overrides `tempo.image.tag` |
| adminApi.initContainers | list | `[]` |  |
| adminApi.nodeSelector | object | `{}` |  |
| adminApi.persistence.subPath | string | `nil` |  |
| adminApi.podAnnotations | object | `{}` |  |
| adminApi.podDisruptionBudget | object | `{}` |  |
| adminApi.podLabels | object | `{}` |  |
| adminApi.readinessProbe.httpGet.path | string | `"/ready"` |  |
| adminApi.readinessProbe.httpGet.port | string | `"http-metrics"` |  |
| adminApi.readinessProbe.initialDelaySeconds | int | `45` |  |
| adminApi.replicas | int | `1` |  |
| adminApi.resources.requests.cpu | string | `"10m"` |  |
| adminApi.resources.requests.memory | string | `"32Mi"` |  |
| adminApi.securityContext | object | `{}` |  |
| adminApi.service.annotations | object | `{}` |  |
| adminApi.service.labels | object | `{}` |  |
| adminApi.strategy.rollingUpdate.maxSurge | int | `0` |  |
| adminApi.strategy.rollingUpdate.maxUnavailable | int | `1` |  |
| adminApi.strategy.type | string | `"RollingUpdate"` |  |
| adminApi.terminationGracePeriodSeconds | int | `60` |  |
| adminApi.tolerations | list | `[]` |  |
| adminApi.topologySpreadConstraints | string | Defaults to allow skew no more than 1 node per AZ | topologySpread for admin-api pods. Passed through `tpl` and, thus, to be configured as string |
| backendScheduler | object | `{"affinity":"podAntiAffinity:\n  preferredDuringSchedulingIgnoredDuringExecution:\n    - weight: 100\n      podAffinityTerm:\n        labelSelector:\n          matchLabels:\n            {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"backend-scheduler\") | nindent 12 }}\n        topologyKey: kubernetes.io/hostname\n    - weight: 75\n      podAffinityTerm:\n        labelSelector:\n          matchLabels:\n            {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"backend-scheduler\") | nindent 12 }}\n        topologyKey: topology.kubernetes.io/zone\n","annotations":{},"config":{"backend_flush_interval":"1m","job_timeout":"15s","local_work_path":"/var/tempo","maintenance_interval":"1m","provider":{"compaction":{"compaction":{"block_retention":"48h","compacted_block_retention":"1h","compaction_window":"1h","max_block_bytes":107374182400,"max_compaction_objects":6000000,"retention_concurrency":10},"max_compaction_level":0,"max_input_blocks":4,"max_jobs_per_tenant":1000,"measure_interval":"1m","min_cycle_interval":"30s","min_input_blocks":2},"retention":{"interval":"1h"}},"work":{"dead_job_timeout":"24h","prune_age":"1h"}},"dnsConfig":{},"enabled":true,"extraArgs":[],"extraContainers":[],"extraEnv":[],"extraEnvFrom":[],"extraPorts":[],"extraVolumeMounts":[],"extraVolumes":[],"hostAliases":[],"image":{"pullSecrets":[],"registry":null,"repository":null,"tag":null},"initContainers":[],"labels":{},"livenessProbe":{},"nodeSelector":{},"persistence":{"annotations":{},"enableStatefulSetRecreationForSizeChange":false,"enabled":false,"inMemory":false,"labels":{},"size":"10Gi","storageClass":null},"persistentVolumeClaimRetentionPolicy":{"enabled":false,"whenDeleted":"Retain","whenScaled":"Retain"},"podAnnotations":{},"podLabels":{},"priorityClassName":null,"readinessProbe":{},"resources":{},"service":{"annotations":{}},"startupProbe":{},"statefulStrategy":{"rollingUpdate":{"partition":0}},"terminationGracePeriodSeconds":30,"tolerations":[],"topologySpreadConstraints":"- maxSkew: 1\n  topologyKey: topology.kubernetes.io/zone\n  whenUnsatisfiable: ScheduleAnyway\n  labelSelector:\n    matchLabels:\n      {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"backend-scheduler\") | nindent 6 }}\n","walEmptyDir":{}}` | EXPERIMENTAL Feature, disabled by default Configuration for the backend-scheduler |
| backendScheduler.affinity | string | Soft node and soft zone anti-affinity | Affinity for backend-scheduler pods. Passed through `tpl` and, thus, to be configured as string |
| backendScheduler.annotations | object | `{}` | Annotations for backend-scheduler StatefulSet |
| backendScheduler.config.backend_flush_interval | string | `"1m"` | How often to flush the work cache to backend storage |
| backendScheduler.config.job_timeout | string | `"15s"` | How long to wait for a worker to complete a job before timing out internally |
| backendScheduler.config.local_work_path | string | `"/var/tempo"` | Path to store local work cache files |
| backendScheduler.config.maintenance_interval | string | `"1m"` | How often to perform maintenance tasks (pruning old jobs, checking for dead jobs, etc.) |
| backendScheduler.config.provider | object | `{"compaction":{"compaction":{"block_retention":"48h","compacted_block_retention":"1h","compaction_window":"1h","max_block_bytes":107374182400,"max_compaction_objects":6000000,"retention_concurrency":10},"max_compaction_level":0,"max_input_blocks":4,"max_jobs_per_tenant":1000,"measure_interval":"1m","min_cycle_interval":"30s","min_input_blocks":2},"retention":{"interval":"1h"}}` | Provider configuration for job generation |
| backendScheduler.config.provider.compaction | object | `{"compaction":{"block_retention":"48h","compacted_block_retention":"1h","compaction_window":"1h","max_block_bytes":107374182400,"max_compaction_objects":6000000,"retention_concurrency":10},"max_compaction_level":0,"max_input_blocks":4,"max_jobs_per_tenant":1000,"measure_interval":"1m","min_cycle_interval":"30s","min_input_blocks":2}` | Compaction job configuration |
| backendScheduler.config.provider.compaction.compaction | object | `{"block_retention":"48h","compacted_block_retention":"1h","compaction_window":"1h","max_block_bytes":107374182400,"max_compaction_objects":6000000,"retention_concurrency":10}` | Compaction configuration |
| backendScheduler.config.provider.compaction.compaction.block_retention | string | `"48h"` | Duration to keep blocks |
| backendScheduler.config.provider.compaction.compaction.compaction_window | string | `"1h"` | Blocks in this time window will be compacted together |
| backendScheduler.config.provider.compaction.compaction.max_block_bytes | int | `107374182400` | https://github.com/grafana/tempo/discussions/5301 |
| backendScheduler.config.provider.compaction.compaction.max_compaction_objects | int | `6000000` | Maximum number of traces in a compacted block. WARNING: Deprecated. Use max_block_bytes instead. |
| backendScheduler.config.provider.compaction.compaction.retention_concurrency | int | `10` | Number of tenants to process in parallel during retention |
| backendScheduler.config.provider.compaction.max_compaction_level | int | `0` | Maximum number of compaction jobs to create per tenant |
| backendScheduler.config.provider.compaction.max_input_blocks | int | `4` | Maximum number of blocks to compact together |
| backendScheduler.config.provider.compaction.max_jobs_per_tenant | int | `1000` | Maximum compaction level (0 means no limit) |
| backendScheduler.config.provider.compaction.measure_interval | string | `"1m"` | How often to measure tenant block lists and create new compaction jobs |
| backendScheduler.config.provider.compaction.min_cycle_interval | string | `"30s"` | Minimum time between compaction cycles for a tenant |
| backendScheduler.config.provider.compaction.min_input_blocks | int | `2` | Minimum number of blocks required for compaction |
| backendScheduler.config.provider.retention | object | `{"interval":"1h"}` | Retention job configuration |
| backendScheduler.config.provider.retention.interval | string | `"1h"` | How often to check for blocks that need to be deleted due to retention |
| backendScheduler.config.work | object | `{"dead_job_timeout":"24h","prune_age":"1h"}` | Work cache configuration |
| backendScheduler.config.work.dead_job_timeout | string | `"24h"` | After this duration, jobs that have not been updated are considered dead and will be reassigned. |
| backendScheduler.config.work.prune_age | string | `"1h"` | How long to keep completed or failed jobs in the work cache before pruning them. |
| backendScheduler.dnsConfig | object | `{}` | Pod DNS config for this component. Falls back to `defaults.dnsConfig`, then `tempo.dnsConfig`. |
| backendScheduler.enabled | bool | `true` | should be deployed. |
| backendScheduler.extraArgs | list | `[]` | Additional CLI args for the backend-scheduler |
| backendScheduler.extraContainers | list | `[]` | Containers to add to the backend-scheduler pods |
| backendScheduler.extraEnv | list | `[]` | Environment variables to add to the backend-scheduler pod |
| backendScheduler.extraEnvFrom | list | `[]` | Environment variables from secrets or configmaps to add to the backend-scheduler pod |
| backendScheduler.extraPorts | list | `[]` | Additional ports to expose on the backend-scheduler container Standard ports (grpc, http-metrics, http-memberlist) are always added automatically. |
| backendScheduler.extraVolumeMounts | list | `[]` | Extra volumes for backend-scheduler pod |
| backendScheduler.extraVolumes | list | `[]` | Extra volumes for backend-scheduler StatefulSet |
| backendScheduler.hostAliases | list | `[]` | hostAliases to add |
| backendScheduler.image.pullSecrets | list | `[]` | Optional list of imagePullSecrets. Overrides `tempo.image.pullSecrets` |
| backendScheduler.image.registry | string | `nil` | The Docker registry for the backend-scheduler image. Overrides `tempo.image.registry` |
| backendScheduler.image.repository | string | `nil` | Docker image repository for the backend-scheduler image. Overrides `tempo.image.repository` |
| backendScheduler.image.tag | string | `nil` | Docker image tag for the backend-scheduler image. Overrides `tempo.image.tag` |
| backendScheduler.initContainers | list | `[]` | Init containers to add to the backend-scheduler pod |
| backendScheduler.labels | object | `{}` | Labels for the backend-scheduler StatefulSet |
| backendScheduler.livenessProbe | object | `{}` | Liveness probe for backend-scheduler pod. Deep-merged over `tempo.livenessProbe`. |
| backendScheduler.nodeSelector | object | `{}` | Node selector for backend-scheduler pod |
| backendScheduler.persistence | object | `{"annotations":{},"enableStatefulSetRecreationForSizeChange":false,"enabled":false,"inMemory":false,"labels":{},"size":"10Gi","storageClass":null}` | Persistence configuration for backend-scheduler |
| backendScheduler.persistence.annotations | object | `{}` | Annotations for backend-scheduler's persist volume claim |
| backendScheduler.persistence.enableStatefulSetRecreationForSizeChange | bool | `false` | Enable StatefulSetRecreation for changes to PVC size |
| backendScheduler.persistence.enabled | bool | `false` | Enable creating a PVC for the backend-scheduler data volume, so its local work path survives a pod restart instead of being lost with the emptyDir. |
| backendScheduler.persistence.inMemory | bool | `false` | use emptyDir with ramdisk instead of PVC. **Please note that all data in backend-scheduler will be lost on pod restart** |
| backendScheduler.persistence.labels | object | `{}` | Labels for backend-scheduler's persist volume claim |
| backendScheduler.persistence.size | string | `"10Gi"` | Size of persistent or memory disk |
| backendScheduler.persistence.storageClass | string | `nil` | Storage class to be used. If defined, storageClassName: <storageClass>. If set to "-", storageClassName: "", which disables dynamic provisioning. If empty or set to null, no storageClassName spec is set, choosing the default provisioner (gp2 on AWS, standard on GKE, AWS, and OpenStack). |
| backendScheduler.persistentVolumeClaimRetentionPolicy.enabled | bool | `false` | Enable Persistent volume retention policy for StatefulSet |
| backendScheduler.persistentVolumeClaimRetentionPolicy.whenDeleted | string | `"Retain"` | Volume retention behavior that applies when the StatefulSet is deleted |
| backendScheduler.persistentVolumeClaimRetentionPolicy.whenScaled | string | `"Retain"` | Volume retention behavior when the replica count of the StatefulSet is reduced |
| backendScheduler.podAnnotations | object | `{}` | Annotations for backend-scheduler pod |
| backendScheduler.podLabels | object | `{}` | Labels for backend-scheduler pod |
| backendScheduler.priorityClassName | string | `nil` | The name of the PriorityClass for backend-scheduler pod |
| backendScheduler.readinessProbe | object | `{}` | Readiness probe for backend-scheduler pod. Deep-merged over `tempo.readinessProbe`. |
| backendScheduler.resources | object | `{}` | Resource requests and limits for the backend-scheduler |
| backendScheduler.service.annotations | object | `{}` | Annotations for backend-scheduler service |
| backendScheduler.startupProbe | object | `{}` | Startup probe for backend-scheduler pod. Deep-merged over `tempo.startupProbe`. |
| backendScheduler.statefulStrategy | object | `{"rollingUpdate":{"partition":0}}` | updateStrategy of the backend-scheduler statefulset. |
| backendScheduler.terminationGracePeriodSeconds | int | `30` | Grace period to allow the backend-scheduler to shutdown before it is killed |
| backendScheduler.tolerations | list | `[]` | Tolerations for backend-scheduler pod |
| backendScheduler.topologySpreadConstraints | string | Defaults to allow skew no more then 1 node per AZ | topologySpread for backend-scheduler pods. Passed through `tpl` and, thus, to be configured as string |
| backendScheduler.walEmptyDir | object | `{}` | Spec for the `data` volume when persistence is disabled. By default an empty `emptyDir: {}`; set e.g. `sizeLimit` or `medium: Memory` as needed. |
| backendWorker.affinity | string | Soft node and soft zone anti-affinity | Affinity for backend-worker pods. Passed through `tpl` and, thus, to be configured as string |
| backendWorker.annotations | object | `{}` | Annotations for backend-worker StatefulSet |
| backendWorker.autoscaling | object | `{"enabled":false,"hpa":{"behavior":{},"enabled":false,"targetCPUUtilizationPercentage":100,"targetMemoryUtilizationPercentage":null},"keda":{"advanced":{},"annotations":{},"cooldownPeriod":null,"enabled":false,"fallback":{},"initialCooldownPeriod":null,"pollingInterval":null,"triggers":[]},"maxReplicas":3,"minReplicas":1}` | Autoscaling configurations |
| backendWorker.autoscaling.enabled | bool | `false` | Enable autoscaling for the backend-worker |
| backendWorker.autoscaling.hpa | object | `{"behavior":{},"enabled":false,"targetCPUUtilizationPercentage":100,"targetMemoryUtilizationPercentage":null}` | Autoscaling via HPA object |
| backendWorker.autoscaling.hpa.behavior | object | `{}` | Autoscaling behavior configuration for the backend-worker |
| backendWorker.autoscaling.hpa.targetCPUUtilizationPercentage | int | `100` | Target CPU utilisation percentage for the backend-worker |
| backendWorker.autoscaling.hpa.targetMemoryUtilizationPercentage | string | `nil` | Target memory utilisation percentage for the backend-worker |
| backendWorker.autoscaling.keda | object | `{"advanced":{},"annotations":{},"cooldownPeriod":null,"enabled":false,"fallback":{},"initialCooldownPeriod":null,"pollingInterval":null,"triggers":[]}` | Autoscaling via keda/ScaledObject |
| backendWorker.autoscaling.keda.triggers | list | `[]` | List of autoscaling triggers for the compactor |
| backendWorker.autoscaling.maxReplicas | int | `3` | Maximum autoscaling replicas for the backend-worker |
| backendWorker.autoscaling.minReplicas | int | `1` | Minimum autoscaling replicas for the backend-worker |
| backendWorker.config.backend_scheduler_client.grpc_client_config | object | `{}` | gRPC client configuration |
| backendWorker.config.backoff | object | `{"max_period":"1m","max_retries":0,"min_period":"100ms"}` | Backoff configuration for retrying failed jobs |
| backendWorker.config.compaction | object | `{}` | .Values.backendScheduler.compaction.compaction will be used |
| backendWorker.config.finish_on_shutdown_timeout | string | `"30s"` | Timeout for finishing the current job before shutting down the worker |
| backendWorker.dnsConfig | object | `{}` | Pod DNS config for this component. Falls back to `defaults.dnsConfig`, then `tempo.dnsConfig`. |
| backendWorker.extraArgs | list | `[]` | Additional CLI args for the backend-worker |
| backendWorker.extraContainers | list | `[]` | Containers to add to the backend-worker pods |
| backendWorker.extraEnv | list | `[]` | Environment variables to add to the backend-worker pods |
| backendWorker.extraEnvFrom | list | `[]` | Environment variables from secrets or configmaps to add to the backend-worker pods |
| backendWorker.extraVolumeMounts | list | `[]` | Extra volumes for backend-worker pods |
| backendWorker.extraVolumes | list | `[]` | Extra volumes for backend-worker StatefulSet |
| backendWorker.hostAliases | list | `[]` | hostAliases to add |
| backendWorker.image.pullSecrets | list | `[]` | Optional list of imagePullSecrets. Overrides `tempo.image.pullSecrets` |
| backendWorker.image.registry | string | `nil` | The Docker registry for the backend-worker image. Overrides `tempo.image.registry` |
| backendWorker.image.repository | string | `nil` | Docker image repository for the backend-worker image. Overrides `tempo.image.repository` |
| backendWorker.image.tag | string | `nil` | Docker image tag for the backend-worker image. Overrides `tempo.image.tag` |
| backendWorker.initContainers | list | `[]` | Init containers to add to the backend-worker pods |
| backendWorker.labels | object | `{}` | Labels for the backend-worker StatefulSet |
| backendWorker.livenessProbe | object | `{}` | Liveness probe for backend-worker pods. Deep-merged over `tempo.livenessProbe`. |
| backendWorker.nodeSelector | object | `{}` | Node selector for backend-worker pods |
| backendWorker.persistentVolumeClaimRetentionPolicy.enabled | bool | `false` | Enable Persistent volume retention policy for StatefulSet |
| backendWorker.persistentVolumeClaimRetentionPolicy.whenDeleted | string | `"Retain"` | Volume retention behavior that applies when the StatefulSet is deleted |
| backendWorker.persistentVolumeClaimRetentionPolicy.whenScaled | string | `"Retain"` | Volume retention behavior when the replica count of the StatefulSet is reduced |
| backendWorker.podAnnotations | object | `{}` | Annotations for backend-worker pods |
| backendWorker.podLabels | object | `{}` | Labels for backend-worker pods |
| backendWorker.priorityClassName | string | `nil` | The name of the PriorityClass for backend-worker pods |
| backendWorker.readinessProbe | object | `{}` | Readiness probe for backend-worker pods. Deep-merged over `tempo.readinessProbe`. |
| backendWorker.replicas | int | `1` | Number of replicas for the backend-worker |
| backendWorker.resources | object | `{}` | Resource requests and limits for the backend-worker |
| backendWorker.service.annotations | object | `{}` | Annotations for backend-worker service |
| backendWorker.startupProbe | object | `{}` | Startup probe for backend-worker pods. Deep-merged over `tempo.startupProbe`. |
| backendWorker.statefulStrategy | object | `{"rollingUpdate":{"partition":0}}` | updateStrategy of the backend-worker statefulset. |
| backendWorker.terminationGracePeriodSeconds | int | `30` | Grace period to allow the backend-worker to shutdown before it is killed |
| backendWorker.tolerations | list | `[]` | Tolerations for backend-worker pods |
| backendWorker.topologySpreadConstraints | string | Defaults to allow skew no more then 1 node per AZ | topologySpread for backend-worker pods. Passed through `tpl` and, thus, to be configured as string |
| blockBuilder.affinity | string | `"podAntiAffinity:\n  preferredDuringSchedulingIgnoredDuringExecution:\n    - weight: 100\n      podAffinityTerm:\n        labelSelector:\n          matchLabels:\n            {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"block-builder\") | nindent 12 }}\n        topologyKey: kubernetes.io/hostname\n"` | Affinity for block-builder pods. Passed through `tpl`. |
| blockBuilder.annotations | object | `{}` | Annotations for the block-builder StatefulSet |
| blockBuilder.config.partitions_per_instance | int | `1` | Number of Kafka partitions each block-builder instance consumes. Each pod consumes this many partitions starting from its ordinal * partitions_per_instance. |
| blockBuilder.dnsConfig | object | `{}` | Pod DNS config for this component. Falls back to `defaults.dnsConfig`, then `tempo.dnsConfig`. |
| blockBuilder.enabled | bool | `true` | Enable the block-builder. Requires ingest.kafka.address to be set. |
| blockBuilder.extraArgs | list | `[]` | Additional CLI args for the block-builder |
| blockBuilder.extraContainers | list | `[]` | Containers to add to the block-builder pods |
| blockBuilder.extraEnv | list | `[]` | Environment variables to add to the block-builder pods |
| blockBuilder.extraEnvFrom | list | `[]` | Environment variables from secrets or configmaps to add to the block-builder pods |
| blockBuilder.extraPorts | list | `[]` | Additional ports to expose on the block-builder container |
| blockBuilder.extraVolumeMounts | list | `[]` | Extra volumes for block-builder pods |
| blockBuilder.extraVolumes | list | `[]` | Extra volumes for block-builder StatefulSet |
| blockBuilder.hostAliases | list | `[]` | hostAliases to add |
| blockBuilder.image.pullSecrets | list | `[]` | Optional list of imagePullSecrets. Overrides `tempo.image.pullSecrets` |
| blockBuilder.image.registry | string | `nil` | The Docker registry for the block-builder image. Overrides `tempo.image.registry` |
| blockBuilder.image.repository | string | `nil` | Docker image repository for the block-builder image. Overrides `tempo.image.repository` |
| blockBuilder.image.tag | string | `nil` | Docker image tag for the block-builder image. Overrides `tempo.image.tag` |
| blockBuilder.initContainers | list | `[]` | Init containers to add to the block-builder pod |
| blockBuilder.labels | object | `{}` | Labels for the block-builder StatefulSet |
| blockBuilder.livenessProbe | object | `{}` | Liveness probe for block-builder pods. Deep-merged over `tempo.livenessProbe`. |
| blockBuilder.maxUnavailable | int | `1` | Pod Disruption Budget maxUnavailable |
| blockBuilder.nodeSelector | object | `{}` | Node selector for block-builder pods |
| blockBuilder.podAnnotations | object | `{}` | Annotations for block-builder pods |
| blockBuilder.podDisruptionBudget | object | `{"enabled":true,"unhealthyPodEvictionPolicy":""}` | Pod Disruption Budget configuration |
| blockBuilder.podDisruptionBudget.enabled | bool | `true` | Enable PodDisruptionBudget for block-builder |
| blockBuilder.podDisruptionBudget.unhealthyPodEvictionPolicy | string | `""` | Set unhealthyPodEvictionPolicy for the block-builder PodDisruptionBudget. Requires policy/v1. |
| blockBuilder.podLabels | object | `{}` | Labels for block-builder pods |
| blockBuilder.priorityClassName | string | `nil` | The name of the PriorityClass for block-builder pods |
| blockBuilder.readinessProbe | object | `{}` | Readiness probe for block-builder pods. Deep-merged over `tempo.readinessProbe`. |
| blockBuilder.replicas | int | `3` | Number of replicas. Must equal the Kafka partition count. |
| blockBuilder.resources | object | `{}` | Resource requests and limits for the block-builder |
| blockBuilder.service.annotations | object | `{}` | Annotations for block-builder service |
| blockBuilder.startupProbe | object | `{}` | Startup probe for block-builder pods. Deep-merged over `tempo.startupProbe`. |
| blockBuilder.statefulStrategy | object | `{"rollingUpdate":{"partition":0}}` | updateStrategy of the block-builder StatefulSet |
| blockBuilder.terminationGracePeriodSeconds | int | `300` | Grace period to allow the block-builder to flush its WAL before being killed |
| blockBuilder.tolerations | list | `[]` | Tolerations for block-builder pods |
| blockBuilder.topologySpreadConstraints | string | `"- maxSkew: 1\n  topologyKey: topology.kubernetes.io/zone\n  whenUnsatisfiable: ScheduleAnyway\n  labelSelector:\n    matchLabels:\n      {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"block-builder\") | nindent 6 }}\n"` | topologySpread for block-builder pods. Passed through `tpl`. |
| cache.caches[0].memcached.consistent_hash | bool | `true` |  |
| cache.caches[0].memcached.host | string | `"{{ include \"tempo.fullname\" . }}-memcached"` |  |
| cache.caches[0].memcached.service | string | `"memcached-client"` |  |
| cache.caches[0].memcached.timeout | string | `"500ms"` |  |
| cache.caches[0].roles[0] | string | `"parquet-footer"` |  |
| cache.caches[0].roles[1] | string | `"bloom"` |  |
| cache.caches[0].roles[2] | string | `"frontend-search"` |  |
| config | string | See values.yaml | Config file contents for Tempo distributed. Passed through the `tpl` function to allow templating |
| configStorageType | string | `"ConfigMap"` | Defines what kind of object stores the configuration, a ConfigMap or a Secret. In order to move sensitive information (such as credentials) from the ConfigMap/Secret to a more secure location (e.g. vault), it is possible to use [environment variables in the configuration](https://grafana.com/docs/mimir/latest/operators-guide/configuring/reference-configuration-parameters/#use-environment-variables-in-the-configuration). Such environment variables can be then stored in a separate Secret and injected via the global.extraEnvFrom value. For details about environment injection from a Secret please see [Secrets](https://kubernetes.io/docs/concepts/configuration/secret/#use-case-as-container-environment-variables). |
| defaults | object | `{"affinity":{},"containerSecurityContext":{},"dnsConfig":{},"extraArgs":[],"extraEnv":[],"extraEnvFrom":[],"extraVolumeMounts":[],"extraVolumes":[],"livenessProbe":{"httpGet":{"path":"/status/version","port":"http-metrics"},"initialDelaySeconds":60,"timeoutSeconds":5},"nodeSelector":{},"podAnnotations":{},"podLabels":{},"podSecurityContext":{},"priorityClassName":"","readinessProbe":{"httpGet":{"path":"/ready","port":"http-metrics"},"initialDelaySeconds":30,"timeoutSeconds":1},"resources":{},"startupProbe":{},"statefulSetRecreateJob":{"image":{"registry":"registry.k8s.io","repository":"kubectl","tag":null}},"tolerations":[]}` | Default values applied to every pod in this chart. These values are overridden by component-specific settings. |
| defaults.affinity | object | `{}` | Default affinity for all pods |
| defaults.containerSecurityContext | object | `{}` | Default container-level security context for all containers |
| defaults.dnsConfig | object | `{}` | Default pod DNS config for all pods. Overridden per component by `<component>.dnsConfig`; falls back to `tempo.dnsConfig`. |
| defaults.extraArgs | list | `[]` | Default extra CLI args for all Tempo binary pods |
| defaults.extraEnv | list | `[]` | Default extra environment variables for all pods |
| defaults.extraEnvFrom | list | `[]` | Default extra environment variables from ConfigMaps or Secrets for all pods |
| defaults.extraVolumeMounts | list | `[]` | Default extra volume mounts for all pods |
| defaults.extraVolumes | list | `[]` | Default extra volumes for all pods |
| defaults.livenessProbe | object | `{"httpGet":{"path":"/status/version","port":"http-metrics"},"initialDelaySeconds":60,"timeoutSeconds":5}` | Default liveness probe for all Tempo binary pods. `tempo.livenessProbe` and `<component>.livenessProbe` are deep-merged over it, in that order. A handler (`httpGet`, `tcpSocket`, `exec`, `grpc`) set at a higher level replaces an inherited handler of a different type. Set `enabled: false` at any level to disable the probe; a higher level can set `enabled: true` to restore it. It calls `/status/version`, which answers as soon as the HTTP server is up, rather than `/ready`, because `/ready` also fails while a component is healthy but not ready for traffic: a live-store replaying its WAL and catching up with Kafka, or a query-frontend with no querier connected. A liveness probe on `/ready` restarts those pods instead. |
| defaults.nodeSelector | object | `{}` | Default node selector for all pods |
| defaults.podAnnotations | object | `{}` | Default annotations for all pods |
| defaults.podLabels | object | `{}` | Default labels for all pods |
| defaults.podSecurityContext | object | `{}` | Default pod-level security context for all pods |
| defaults.priorityClassName | string | `""` | Default priority class name for all pods |
| defaults.readinessProbe | object | `{"httpGet":{"path":"/ready","port":"http-metrics"},"initialDelaySeconds":30,"timeoutSeconds":1}` | Default readiness probe for all Tempo binary pods. Merged like `defaults.livenessProbe`. |
| defaults.resources | object | `{}` | Default resource requests and limits for all pods |
| defaults.startupProbe | object | `{}` | Default startup probe for all Tempo binary pods. Disabled by default. Merged like `defaults.livenessProbe`. |
| defaults.statefulSetRecreateJob.image.registry | string | `"registry.k8s.io"` | Registry for the StatefulSet recreate hook Job image. `global.image.registry` does not apply to this image. |
| defaults.statefulSetRecreateJob.image.repository | string | `"kubectl"` | Repository for the StatefulSet recreate hook Job image |
| defaults.statefulSetRecreateJob.image.tag | string | `nil` | Image tag for the StatefulSet recreate hook Job. Defaults to the cluster version as `vMAJOR.MINOR.PATCH`, with vendor suffixes such as `-eks-...` removed |
| defaults.tolerations | list | `[]` | Default tolerations for all pods |
| distributor.affinity | string | Soft node and soft zone anti-affinity | Affinity for distributor pods. Passed through `tpl` and, thus, to be configured as string |
| distributor.annotations | object | `{}` | Annotations for distributor deployment |
| distributor.appProtocol | object | `{"grpc":null}` | Adds the appProtocol field to the distributor service. This allows distributor to work with istio protocol selection. |
| distributor.appProtocol.grpc | string | `nil` | Set the optional gRPC service protocol. Ex: "grpc", "http2" or "https" |
| distributor.autoscaling.behavior | object | `{}` | Autoscaling behavior configuration for the distributor |
| distributor.autoscaling.enabled | bool | `false` | Enable autoscaling for the distributor |
| distributor.autoscaling.maxReplicas | int | `3` | Maximum autoscaling replicas for the distributor |
| distributor.autoscaling.minReplicas | int | `1` | Minimum autoscaling replicas for the distributor |
| distributor.autoscaling.targetCPUUtilizationPercentage | int | `60` | Target CPU utilisation percentage for the distributor |
| distributor.autoscaling.targetMemoryUtilizationPercentage | string | `nil` | Target memory utilisation percentage for the distributor |
| distributor.config.cost_attribution.enabled | bool | `false` | Enables the "cost-attribution" usage tracker. Per-tenant attributes are configured in overrides. |
| distributor.config.cost_attribution.max_cardinality | int | `10000` | Maximum number of series per tenant. |
| distributor.config.cost_attribution.stale_duration | string | `"15m0s"` | Once a metrics series is deleted, it won't be emitted anymore, keeping active series low. |
| distributor.config.extend_writes | string | `nil` | Disables write extension with inactive ingesters |
| distributor.config.log_discarded_spans.enabled | bool | `false` |  |
| distributor.config.log_discarded_spans.filter_by_status_error | bool | `false` |  |
| distributor.config.log_discarded_spans.include_all_attributes | bool | `false` |  |
| distributor.config.log_received_spans | object | `{"enabled":false,"filter_by_status_error":false,"include_all_attributes":false}` | Enable to log every received span to help debug ingestion or calculate span error distributions using the logs |
| distributor.config.log_received_traces | string | `nil` | WARNING: Deprecated. Use log_received_spans instead. |
| distributor.config.max_attribute_bytes | string | `nil` | Trace Attribute bytes limit. This is the maximum number of bytes that can be used in a trace. 0 for no limit. Set to null to omit from config. |
| distributor.dnsConfig | object | `{}` | Pod DNS config for this component. Falls back to `defaults.dnsConfig`, then `tempo.dnsConfig`. |
| distributor.extraArgs | list | `[]` | Additional CLI args for the distributor |
| distributor.extraContainers | list | `[]` | Containers to add to the distributor pod |
| distributor.extraEnv | list | `[]` | Environment variables to add to the distributor pods |
| distributor.extraEnvFrom | list | `[]` | Environment variables from secrets or configmaps to add to the distributor pods |
| distributor.extraPorts | list | `[]` | Additional ports to expose on the distributor container (e.g. trace receiver ports). Standard ports (http-metrics, http-memberlist) are always added automatically. |
| distributor.extraVolumeMounts | list | `[]` | Extra volumes for distributor pods |
| distributor.extraVolumes | list | `[]` | Extra volumes for distributor deployment |
| distributor.hostAliases | list | `[]` | hostAliases to add |
| distributor.image.pullSecrets | list | `[]` | Optional list of imagePullSecrets. Overrides `tempo.image.pullSecrets` |
| distributor.image.registry | string | `nil` | The Docker registry for the distributor image. Overrides `tempo.image.registry` |
| distributor.image.repository | string | `nil` | Docker image repository for the distributor image. Overrides `tempo.image.repository` |
| distributor.image.tag | string | `nil` | Docker image tag for the distributor image. Overrides `tempo.image.tag` |
| distributor.initContainers | list | `[]` | Init containers to add to the distributor pods |
| distributor.lifecycle | object | `{}` | Container lifecycle hooks for the distributor |
| distributor.livenessProbe | object | `{}` | Liveness probe for distributor pods. Deep-merged over `tempo.livenessProbe`. |
| distributor.maxUnavailable | int | `1` | Pod Disruption Budget maxUnavailable |
| distributor.minReadySeconds | int | `10` | Minimum number of seconds for which a newly created Pod should be ready without any of its containers crashing/terminating |
| distributor.nodeSelector | object | `{}` | Node selector for distributor pods |
| distributor.podAnnotations | object | `{}` | Annotations for distributor pods |
| distributor.podDisruptionBudget | object | `{"enabled":true,"unhealthyPodEvictionPolicy":""}` | Pod Disruption Budget configuration |
| distributor.podDisruptionBudget.enabled | bool | `true` | Enable PodDisruptionBudget for distributor |
| distributor.podDisruptionBudget.unhealthyPodEvictionPolicy | string | `""` | Set unhealthyPodEvictionPolicy for the distributor PodDisruptionBudget. Requires policy/v1. |
| distributor.podLabels | object | `{}` | Labels for distributor pods |
| distributor.priorityClassName | string | `nil` | The name of the PriorityClass for distributor pods |
| distributor.readinessProbe | object | `{}` | Readiness probe for distributor pods. Deep-merged over `tempo.readinessProbe`. |
| distributor.replicas | int | `1` | Number of replicas for the distributor |
| distributor.resources | object | `{}` | Resource requests and limits for the distributor |
| distributor.service.annotations | object | `{}` | Annotations for distributor service |
| distributor.service.externalTrafficPolicy | string | `nil` | If type is LoadBalancer you can set it to 'Local' [preserve the client source IP](https://kubernetes.io/docs/tasks/access-application-cluster/create-external-load-balancer/#preserving-the-client-source-ip) |
| distributor.service.internalTrafficPolicy | string | `"Cluster"` | https://kubernetes.io/docs/concepts/services-networking/service-traffic-policy/ |
| distributor.service.labels | object | `{}` | Labels for distributor service |
| distributor.service.loadBalancerIP | string | `""` | If type is LoadBalancer you can assign the IP to the LoadBalancer |
| distributor.service.loadBalancerSourceRanges | list | `[]` | If type is LoadBalancer limit incoming traffic from IPs. |
| distributor.service.trafficDistribution | string | `nil` | Traffic distribution for the distributor service (PreferSameZone or PreferSameNode). Overrides tempo.service.trafficDistribution. |
| distributor.service.type | string | `"ClusterIP"` | Type of service for the distributor |
| distributor.serviceDiscovery.annotations | object | `{}` | Annotations for distributorDiscovery service |
| distributor.serviceDiscovery.labels | object | `{}` | Labels for distributorDiscovery service |
| distributor.shutdownDelay | string | `"0s"` | On SIGTERM, report not-ready and wait this long before shutdown so the LB drains the pod before connections are cut. "0s" (default) disables. When enabling, keep terminationGracePeriodSeconds above shutdownDelay + server.graceful_shutdown_timeout. |
| distributor.startupProbe | object | `{}` | Startup probe for distributor pods. Deep-merged over `tempo.startupProbe`. |
| distributor.strategy.rollingUpdate.maxSurge | int | `0` |  |
| distributor.strategy.rollingUpdate.maxUnavailable | int | `1` |  |
| distributor.terminationGracePeriodSeconds | int | `30` | Grace period to allow the distributor to shutdown before it is killed |
| distributor.tolerations | list | `[]` | Tolerations for distributor pods |
| distributor.topologySpreadConstraints | string | Defaults to allow skew no more then 1 node per AZ | topologySpread for distributor pods. Passed through `tpl` and, thus, to be configured as string |
| enterprise.enabled | bool | `false` |  |
| enterprise.image.repository | string | `"grafana/enterprise-traces"` | Grafana Enterprise Traces container image repository. Note: for Grafana Tempo use the value 'image.repository' |
| enterprise.image.tag | string | `"v2.8.13"` | Grafana Enterprise Traces container image tag. Note: for Grafana Tempo use the value 'image.tag' |
| enterpriseFederationFrontend.affinity | string | Soft node and soft zone anti-affinity | Affinity for federation-frontend pods. Passed through `tpl` and, thus, to be configured as string |
| enterpriseFederationFrontend.annotations | object | `{}` | Annotations for the federation-frontend Deployment |
| enterpriseFederationFrontend.autoscaling.enabled | bool | `false` | Enable autoscaling for the federation-frontend |
| enterpriseFederationFrontend.autoscaling.maxReplicas | int | `3` | Maximum autoscaling replicas for the federation-frontend |
| enterpriseFederationFrontend.autoscaling.minReplicas | int | `1` | Minimum autoscaling replicas for the federation-frontend |
| enterpriseFederationFrontend.autoscaling.targetCPUUtilizationPercentage | int | `60` | Target CPU utilisation percentage for the federation-frontend |
| enterpriseFederationFrontend.autoscaling.targetMemoryUtilizationPercentage | string | `nil` | Target memory utilisation percentage for the federation-frontend |
| enterpriseFederationFrontend.enabled | bool | `false` | Specifies whether a federation-frontend should be deployed |
| enterpriseFederationFrontend.extraArgs | list | `[]` | Additional CLI args for the federation-frontend |
| enterpriseFederationFrontend.extraEnv | list | `[]` | Environment variables to add to the federation-frontend pods |
| enterpriseFederationFrontend.extraEnvFrom | list | `[]` | Environment variables from secrets or configmaps to add to the federation-frontend pods |
| enterpriseFederationFrontend.extraVolumeMounts | list | `[]` | Extra volumes for federation-frontend pods |
| enterpriseFederationFrontend.extraVolumes | list | `[]` | Extra volumes for federation-frontend deployment |
| enterpriseFederationFrontend.hostAliases | list | `[]` | hostAliases to add |
| enterpriseFederationFrontend.image.pullSecrets | list | `[]` | Optional list of imagePullSecrets. Overrides `tempo.image.pullSecrets` |
| enterpriseFederationFrontend.image.registry | string | `nil` | The Docker registry for the federation-frontend image. Overrides `tempo.image.registry` |
| enterpriseFederationFrontend.image.repository | string | `nil` | Docker image repository for the federation-frontend image. Overrides `tempo.image.repository` |
| enterpriseFederationFrontend.image.tag | string | `nil` | Docker image tag for the federation-frontend image. Overrides `tempo.image.tag` |
| enterpriseFederationFrontend.maxUnavailable | int | `1` | Pod Disruption Budget maxUnavailable |
| enterpriseFederationFrontend.nodeSelector | object | `{}` | Node selector for federation-frontend pods |
| enterpriseFederationFrontend.podAnnotations | object | `{}` | Annotations for federation-frontend pods |
| enterpriseFederationFrontend.podDisruptionBudget | object | `{"enabled":true}` | Pod Disruption Budget configuration |
| enterpriseFederationFrontend.podDisruptionBudget.enabled | bool | `true` | Enable PodDisruptionBudget for enterprise-federation-frontend |
| enterpriseFederationFrontend.podLabels | object | `{}` | Labels for enterpriseFederationFrontend pods |
| enterpriseFederationFrontend.priorityClassName | string | `nil` | The name of the PriorityClass for federation-frontend pods |
| enterpriseFederationFrontend.proxy_targets | list | `[]` |  |
| enterpriseFederationFrontend.replicas | int | `1` | Number of replicas for the federation-frontend |
| enterpriseFederationFrontend.resources | object | `{}` | Resource requests and limits for the federation-frontend |
| enterpriseFederationFrontend.service.annotations | object | `{}` | Annotations for enterpriseFederationFrontend service |
| enterpriseFederationFrontend.service.loadBalancerIP | string | `""` | If type is LoadBalancer you can assign the IP to the LoadBalancer |
| enterpriseFederationFrontend.service.loadBalancerSourceRanges | list | `[]` | If type is LoadBalancer limit incoming traffic from IPs. |
| enterpriseFederationFrontend.service.port | int | `3200` | Port of the federation-frontend service |
| enterpriseFederationFrontend.service.type | string | `"ClusterIP"` | Type of service for the enterpriseFederationFrontend |
| enterpriseFederationFrontend.terminationGracePeriodSeconds | int | `30` | Grace period to allow the federation-frontend to shutdown before it is killed |
| enterpriseFederationFrontend.tolerations | list | `[]` | Tolerations for federation-frontend pods |
| enterpriseFederationFrontend.topologySpreadConstraints | string | Defaults to allow skew no more then 1 node per AZ | topologySpread for federation-frontend pods. Passed through `tpl` and, thus, to be configured as string |
| enterpriseGateway.affinity | string | Soft node and soft zone anti-affinity | Affinity for enterprise-gateway pods. Passed through `tpl` and, thus, to be configured as string |
| enterpriseGateway.annotations | object | `{}` |  |
| enterpriseGateway.containerSecurityContext | object | `{"readOnlyRootFilesystem":true}` | The SecurityContext for enterprise-gateway containers |
| enterpriseGateway.env | list | `[]` |  |
| enterpriseGateway.extraArgs | object | `{}` |  |
| enterpriseGateway.extraContainers | list | `[]` |  |
| enterpriseGateway.extraEnvFrom | list | `[]` |  |
| enterpriseGateway.extraVolumeMounts | list | `[]` |  |
| enterpriseGateway.extraVolumes | list | `[]` |  |
| enterpriseGateway.hostAliases | list | `[]` | hostAliases to add |
| enterpriseGateway.image.pullSecrets | list | `[]` | Optional list of imagePullSecrets. Overrides `tempo.image.pullSecrets` |
| enterpriseGateway.image.registry | string | `nil` | The Docker registry for the enterpriseGateway image. Overrides `tempo.image.registry` |
| enterpriseGateway.image.repository | string | `nil` | Docker image repository for the enterpriseGateway image. Overrides `tempo.image.repository` |
| enterpriseGateway.image.tag | string | `nil` | Docker image tag for the enterpriseGateway image. Overrides `tempo.image.tag` |
| enterpriseGateway.ingress.annotations | object | `{}` | Annotations for the enterprise-gateway ingress |
| enterpriseGateway.ingress.enabled | bool | `false` | Specifies whether an ingress for the enterprise-gateway should be created |
| enterpriseGateway.ingress.hosts | list | `[{"host":"gateway.get.example.com","paths":[{"path":"/"}]}]` | Hosts configuration for the enterprise-gateway ingress |
| enterpriseGateway.ingress.tls | list | `[{"hosts":["gateway.get.example.com"],"secretName":"get-gateway-tls"}]` | TLS configuration for the enterprise-gateway ingress |
| enterpriseGateway.initContainers | list | `[]` |  |
| enterpriseGateway.nodeSelector | object | `{}` |  |
| enterpriseGateway.persistence.subPath | string | `nil` |  |
| enterpriseGateway.podAnnotations | object | `{}` |  |
| enterpriseGateway.podDisruptionBudget | object | `{}` |  |
| enterpriseGateway.podLabels | object | `{}` |  |
| enterpriseGateway.proxy | object | `{}` | Proxy URLs defined in this object will be used if useDefaultProxyURLs is set to false. |
| enterpriseGateway.readinessProbe.httpGet.path | string | `"/ready"` |  |
| enterpriseGateway.readinessProbe.httpGet.port | string | `"http-metrics"` |  |
| enterpriseGateway.readinessProbe.initialDelaySeconds | int | `45` |  |
| enterpriseGateway.replicas | int | `1` |  |
| enterpriseGateway.resources.requests.cpu | string | `"10m"` |  |
| enterpriseGateway.resources.requests.memory | string | `"32Mi"` |  |
| enterpriseGateway.securityContext | object | `{}` |  |
| enterpriseGateway.service.annotations | object | `{}` | Annotations for the enterprise gateway service |
| enterpriseGateway.service.clusterIP | string | `nil` | ClusterIP of the enterprise gateway service |
| enterpriseGateway.service.labels | object | `{}` | Labels for enterprise gateway service |
| enterpriseGateway.service.loadBalancerIP | string | `nil` | Load balancer IP address if service type is LoadBalancer for enterprise gateway service |
| enterpriseGateway.service.port | string | `nil` | Port of the enterprise gateway service; if left undefined, the service will listen on the same port as the pod |
| enterpriseGateway.service.type | string | `"ClusterIP"` | Type of the enterprise gateway service |
| enterpriseGateway.strategy.rollingUpdate.maxSurge | int | `0` |  |
| enterpriseGateway.strategy.rollingUpdate.maxUnavailable | int | `1` |  |
| enterpriseGateway.strategy.type | string | `"RollingUpdate"` |  |
| enterpriseGateway.terminationGracePeriodSeconds | int | `60` |  |
| enterpriseGateway.tolerations | list | `[]` |  |
| enterpriseGateway.topologySpreadConstraints | string | Defaults to allow skew no more than 1 node per AZ | topologySpread for enterprise-gateway pods. Passed through `tpl` and, thus, to be configured as string |
| enterpriseGateway.useDefaultProxyURLs | bool | `true` | If you want to use your own proxy URLs, set this to false. |
| externalConfigSecretName | string | `"{{ include \"tempo.resourceName\" (dict \"ctx\" . \"component\" \"config\") }}"` | Name of the Secret or ConfigMap that contains the configuration (used for naming even if config is internal). |
| externalConfigVersion | string | `"0"` | When 'useExternalConfig' is true, then changing 'externalConfigVersion' triggers restart of services - otherwise changes to the configuration cause a restart. |
| externalRuntimeConfigName | string | `"{{ include \"tempo.resourceName\" (dict \"ctx\" . \"component\" \"runtime\") }}"` | Name of the Secret or ConfigMap that contains the runtime configuration (used for naming even if config is internal). |
| extraObjects | list | `[]` | extraObjects could be utilized to add dynamic manifests via values |
| fullnameOverride | string | `""` |  |
| gateway.affinity | string | Soft node and soft zone anti-affinity | Affinity for gateway pods. Passed through `tpl` and, thus, to be configured as string |
| gateway.annotations | object | `{}` | Annotations for gateway deployment |
| gateway.autoscaling.behavior | object | `{}` | Autoscaling behavior configuration for the gateway |
| gateway.autoscaling.enabled | bool | `false` | Enable autoscaling for the gateway |
| gateway.autoscaling.maxReplicas | int | `3` | Maximum autoscaling replicas for the gateway |
| gateway.autoscaling.minReplicas | int | `1` | Minimum autoscaling replicas for the gateway |
| gateway.autoscaling.targetCPUUtilizationPercentage | int | `60` | Target CPU utilisation percentage for the gateway |
| gateway.autoscaling.targetMemoryUtilizationPercentage | string | `nil` | Target memory utilisation percentage for the gateway |
| gateway.basicAuth.enabled | bool | `false` | Enables basic authentication for the gateway |
| gateway.basicAuth.existingSecret | string | `nil` | Existing basic auth secret to use. Must contain '.htpasswd' |
| gateway.basicAuth.htpasswd | string | `"{{ htpasswd (required \"'gateway.basicAuth.username' is required\" .Values.gateway.basicAuth.username) (required \"'gateway.basicAuth.password' is required\" .Values.gateway.basicAuth.password) }}"` | Uses the specified username and password to compute a htpasswd using Sprig's `htpasswd` function. The value is templated using `tpl`. Override this to use a custom htpasswd, e.g. in case the default causes high CPU load. |
| gateway.basicAuth.password | string | `nil` | The basic auth password for the gateway |
| gateway.basicAuth.username | string | `nil` | The basic auth username for the gateway |
| gateway.enabled | bool | `false` | Specifies whether the gateway should be enabled |
| gateway.extraArgs | list | `[]` | Additional CLI args for the gateway |
| gateway.extraContainers | list | `[]` | Containers to add to the gateway pods |
| gateway.extraEnv | list | `[]` | Environment variables to add to the gateway pods |
| gateway.extraEnvFrom | list | `[]` | Environment variables from secrets or configmaps to add to the gateway pods |
| gateway.extraVolumeMounts | list | `[]` | Volume mounts to add to the gateway pods |
| gateway.extraVolumes | list | `[]` | Volumes to add to the gateway pods |
| gateway.hostAliases | list | `[]` | hostAliases to add |
| gateway.image.pullPolicy | string | `"IfNotPresent"` | The gateway image pull policy |
| gateway.image.pullSecrets | list | `[]` | Optional list of imagePullSecrets. Overrides `global.image.pullSecrets` |
| gateway.image.registry | string | `nil` | The Docker registry for the gateway image. Overrides `global.image.registry` |
| gateway.image.repository | string | `"nginx/nginx-unprivileged"` | The gateway image repository |
| gateway.image.tag | string | `"1.31.10-alpine3.24"` | The gateway image tag |
| gateway.ingress.annotations | object | `{}` | Annotations for the gateway ingress |
| gateway.ingress.enabled | bool | `false` | Specifies whether an ingress for the gateway should be created |
| gateway.ingress.hosts | list | `[{"host":"gateway.tempo.example.com","paths":[{"path":"/"}]}]` | Hosts configuration for the gateway ingress |
| gateway.ingress.labels | object | `{}` | Labels for the gateway ingress |
| gateway.ingress.tls | list | `[{"hosts":["gateway.tempo.example.com"],"secretName":"tempo-gateway-tls"}]` | TLS configuration for the gateway ingress |
| gateway.lifecycle | object | `{}` | Container lifecycle hooks for the gateway |
| gateway.livenessProbe.httpGet.path | string | `"/"` |  |
| gateway.livenessProbe.httpGet.port | string | `"http-metrics"` |  |
| gateway.livenessProbe.initialDelaySeconds | int | `30` |  |
| gateway.livenessProbe.timeoutSeconds | int | `5` |  |
| gateway.maxUnavailable | int | `1` | Pod Disruption Budget maxUnavailable |
| gateway.minReadySeconds | int | `10` | Minimum number of seconds for which a newly created Pod should be ready without any of its containers crashing/terminating |
| gateway.nginxConfig.enableIPv6 | bool | `false` | Configures whether or not NGINX bind IPv6 |
| gateway.nginxConfig.file | string | See values.yaml | Config file contents for Nginx. Passed through the `tpl` function to allow templating |
| gateway.nginxConfig.httpSnippet | string | `""` | Allows appending custom configuration to the http block |
| gateway.nginxConfig.logFormat | string | `"main '$remote_addr - $remote_user [$time_local]  $status '\n        '\"$request\" $body_bytes_sent \"$http_referer\" '\n        '\"$http_user_agent\" \"$http_x_forwarded_for\"';"` | NGINX log format |
| gateway.nginxConfig.mainSnippet | string | `""` | Allows appending custom configuration to the main context |
| gateway.nginxConfig.resolver | string | `""` | Allows overriding the DNS resolver address nginx will use |
| gateway.nginxConfig.serverSnippet | string | `""` | Allows appending custom configuration to the server block |
| gateway.nginxConfig.ssl | bool | `false` | Whether ssl should be appended to the listen directive of the server block or not. |
| gateway.nginxConfig.tlsSecretName | string | `""` | TLS secret name containing the certificate and key to be used if ssl is enabled. The secret must contain 'tls.crt' and 'tls.key'. Required if ssl is true. |
| gateway.nodeSelector | object | `{}` | Node selector for gateway pods |
| gateway.podAnnotations | object | `{}` | Annotations for gateway pods |
| gateway.podDisruptionBudget | object | `{"enabled":true,"unhealthyPodEvictionPolicy":""}` | Pod Disruption Budget configuration |
| gateway.podDisruptionBudget.enabled | bool | `true` | Enable PodDisruptionBudget for gateway |
| gateway.podDisruptionBudget.unhealthyPodEvictionPolicy | string | `""` | Set unhealthyPodEvictionPolicy for the gateway PodDisruptionBudget. Requires policy/v1. |
| gateway.podLabels | object | `{}` | Labels for gateway pods |
| gateway.priorityClassName | string | `nil` | The name of the PriorityClass for gateway pods |
| gateway.readinessProbe.httpGet.path | string | `"/"` |  |
| gateway.readinessProbe.httpGet.port | string | `"http-metrics"` |  |
| gateway.readinessProbe.initialDelaySeconds | int | `15` |  |
| gateway.readinessProbe.timeoutSeconds | int | `1` |  |
| gateway.replicas | int | `1` | Number of replicas for the gateway |
| gateway.resources | object | `{}` | Resource requests and limits for the gateway |
| gateway.route | object | `{"main":{"additionalRules":[],"annotations":{},"apiVersion":"","enabled":false,"filters":[],"hostnames":[],"kind":"HTTPRoute","labels":{},"matches":[{"path":{"type":"PathPrefix","value":"/"}}],"parentRefs":[],"timeouts":{}}}` | Gateway API route configuration for the gateway. Multiple routes can be added by adding a dictionary key like the 'main' route. |
| gateway.route.main.additionalRules | list | `[]` | Additional custom rules that can be added to the route |
| gateway.route.main.annotations | object | `{}` | Route annotations |
| gateway.route.main.apiVersion | string | `""` | Set the route apiVersion, e.g. gateway.networking.k8s.io/v1 or gateway.networking.k8s.io/v1beta1 If not set, the latest available version will be auto-detected |
| gateway.route.main.enabled | bool | `false` | Specifies whether a Gateway API route for the gateway should be created |
| gateway.route.main.filters | list | `[]` | Filters define the filters that are applied to requests that match this rule. |
| gateway.route.main.hostnames | list | `[]` | Hostnames for the route |
| gateway.route.main.kind | string | `"HTTPRoute"` | Set the route kind Valid options are GRPCRoute, HTTPRoute, TCPRoute, TLSRoute, UDPRoute |
| gateway.route.main.labels | object | `{}` | Route labels |
| gateway.route.main.matches | list | `[{"path":{"type":"PathPrefix","value":"/"}}]` | Matches define conditions for matching incoming requests |
| gateway.route.main.parentRefs | list | `[]` | Parent references (gateway to attach to) |
| gateway.route.main.timeouts | object | `{}` | Timeouts define the timeouts that can be configured for an HTTP request. Ref. https://gateway-api.sigs.k8s.io/api-types/httproute/#timeouts-optional |
| gateway.service.additionalPorts | list | `[]` | Additional ports to be opened on gateway service (e.g. for RPC connections) |
| gateway.service.annotations | object | `{}` | Annotations for the gateway service |
| gateway.service.clusterIP | string | `nil` | ClusterIP of the gateway service |
| gateway.service.grpcNodePort | string | `nil` | Node port for the gRPC port if service type is NodePort |
| gateway.service.labels | object | `{}` | Labels for gateway service |
| gateway.service.loadBalancerIP | string | `nil` | Load balancer IP address if service type is LoadBalancer |
| gateway.service.nodePort | string | `nil` | Node port if service type is NodePort |
| gateway.service.port | int | `80` | Port of the gateway service |
| gateway.service.trafficDistribution | string | `nil` | Traffic distribution for the gateway service (PreferSameZone or PreferSameNode). Overrides tempo.service.trafficDistribution. |
| gateway.service.type | string | `"ClusterIP"` | Type of the gateway service |
| gateway.strategy | object | `{}` | Strategy of updating the gateway pods |
| gateway.terminationGracePeriodSeconds | int | `30` | Grace period to allow the gateway to shutdown before it is killed |
| gateway.tolerations | list | `[]` | Tolerations for gateway pods |
| gateway.topologySpreadConstraints | string | Defaults to allow skew no more than 1 node per AZ | topologySpread for gateway pods. Passed through `tpl` and, thus, to be configured as string |
| gateway.verboseLogging | bool | `true` | Enable logging of 2xx and 3xx HTTP requests |
| global.clusterDomain | string | `"cluster.local"` | configures cluster domain ("cluster.local" by default) |
| global.commonLabels | object | `{}` | Adding common labels to all K8S resources including pods |
| global.dnsNamespace | string | `"kube-system"` | configures DNS service namespace |
| global.dnsService | string | `"kube-dns"` | configures DNS service name |
| global.extraArgs | list | `[]` | Common args to add to all pods directly managed by this chart. scope: admin-api, compactor, distributor, enterprise-federation-frontend, gateway, ingester, metrics-generator, querier, query-frontend, tokengen |
| global.extraEnv | list | `[]` | Common environment variables to add to all pods directly managed by this chart. scope: admin-api, compactor, distributor, enterprise-federation-frontend, gateway, ingester, memcached, metrics-generator, querier, query-frontend, tokengen |
| global.extraEnvFrom | list | `[]` | Common environment variables which come from a ConfigMap or Secret to add to all pods directly managed by this chart. scope: admin-api, compactor, distributor, enterprise-federation-frontend, gateway, ingester, memcached, metrics-generator, querier, query-frontend, tokengen |
| global.goSettings.goMemLimitFactor | float | `0.85` | Fraction of the container memory limit used to compute GOMEMLIMIT (e.g. 0.85 = 85%). Set to 0 to disable automatic GOMEMLIMIT injection. |
| global.goSettings.gogc | int | `80` | Value to set for GOGC alongside GOMEMLIMIT. Lowering below the default of 100 reduces heap growth between GC cycles, working in tandem with GOMEMLIMIT to smooth memory usage. Set to 0 to disable automatic GOGC injection. |
| global.image.pullSecrets | list | `[]` | Optional list of imagePullSecrets for all images, excluding enterprise. Names of existing secrets with private container registry credentials. Ref: https://kubernetes.io/docs/concepts/containers/images/#specifying-imagepullsecrets-on-a-pod Example: pullSecrets: [ my-dockerconfigjson-secret ] |
| global.image.registry | string | `"docker.io"` | Overrides the Docker registry globally for all images, excluding enterprise. |
| global.labels | object | `{}` | Adding labels to K8S resources (excluding pods) |
| global.podLabels | object | `{}` | Adding labels to all pods |
| global.priorityClassName | string | `nil` | Overrides the priorityClassName for all pods |
| global.storageClass | string | `nil` | Global storage class to be used for persisted components |
| ingest | object | `{"kafka":{"address":"","auto_create_topic_default_partitions":3,"auto_create_topic_enabled":true,"sasl":{"existingSecret":"","mechanism":"","mskIam":{"accessKey":"","accessKeyKey":"access-key","existingSecret":"","filePath":"","httpSocketPath":"","httpSocketTimeout":"","secretKey":"","secretKeyKey":"secret-key","sessionToken":"","sessionTokenKey":"","userAgent":""},"oauthbearer":{"existingSecret":"","extensions":{},"filePath":"","httpSocketPath":"","httpSocketTimeout":"","token":"","tokenKey":"token","zid":""},"password":"","passwordKey":"password","username":"","usernameKey":"username"},"tls":{"caPath":"","certPath":"","enabled":false,"insecureSkipVerify":false,"keyPath":"","minVersion":"","serverName":""},"topic":"tempo-traces"}}` | Ingest configuration. Sets the top-level `ingest:` block in tempo.yaml. Required for Tempo 3.0 microservices mode. Distributors write spans to Kafka; block-builders and live-stores consume from it. The number of block-builder and live-store replicas must equal the Kafka partition count. |
| ingest.kafka.address | string | `""` | Kafka broker address (e.g. "kafka.kafka-namespace.svc.cluster.local:9092") |
| ingest.kafka.auto_create_topic_default_partitions | int | `3` | Number of partitions for the auto-created topic. Block-builder and live-store replica count must match this value. |
| ingest.kafka.auto_create_topic_enabled | bool | `true` | Automatically create the topic if it does not exist |
| ingest.kafka.sasl.existingSecret | string | `""` | Name of an existing Secret containing `passwordKey` (and `usernameKey` when `username` is not set above). The credentials are injected as env vars and passed to tempo as `-ingest.sasl-username`/`-ingest.sasl-password` CLI flags instead of being inlined into tempo.yaml. Recommended over setting `password` directly. |
| ingest.kafka.sasl.mechanism | string | `""` | SASL mechanism. Must be one of PLAIN, SCRAM-SHA-256, SCRAM-SHA-512, OAUTHBEARER, AWS_MSK_IAM. Empty defaults to PLAIN. |
| ingest.kafka.sasl.mskIam.accessKey | string | `""` | AWS access key ID. Ignored if `existingSecret` is set. Prefer `existingSecret` in production so the value is never inlined into tempo.yaml. |
| ingest.kafka.sasl.mskIam.accessKeyKey | string | `"access-key"` | Key in `existingSecret` containing the AWS access key ID. |
| ingest.kafka.sasl.mskIam.existingSecret | string | `""` | Name of an existing Secret containing `accessKeyKey`/`secretKeyKey` and, optionally, `sessionTokenKey`. When set, `accessKey`/`secretKey`/ `sessionToken` above are ignored and the credentials are injected as env vars and passed to tempo as `-ingest.sasl-msk-iam-*` CLI flags instead of being inlined into tempo.yaml. Recommended over setting the static keys directly. |
| ingest.kafka.sasl.mskIam.filePath | string | `""` | Path to a file containing AWS credentials in JSON format. |
| ingest.kafka.sasl.mskIam.httpSocketPath | string | `""` | Path to a Unix domain socket that serves AWS credentials over HTTP. |
| ingest.kafka.sasl.mskIam.httpSocketTimeout | string | `""` | Timeout for fetching credentials from httpSocketPath (e.g. "10s"). |
| ingest.kafka.sasl.mskIam.secretKey | string | `""` | AWS secret access key. Ignored if `existingSecret` is set. Prefer `existingSecret` in production so the value is never inlined into tempo.yaml. |
| ingest.kafka.sasl.mskIam.secretKeyKey | string | `"secret-key"` | Key in `existingSecret` containing the AWS secret access key. |
| ingest.kafka.sasl.mskIam.sessionToken | string | `""` | Optional AWS session token for temporary credentials. Ignored if `existingSecret` is set. |
| ingest.kafka.sasl.mskIam.sessionTokenKey | string | `""` | Key in `existingSecret` containing the AWS session token. Empty by default (session token is optional); set this only when `existingSecret` contains this key, otherwise pods fail to start. |
| ingest.kafka.sasl.mskIam.userAgent | string | `""` | Optional user agent string. |
| ingest.kafka.sasl.oauthbearer.existingSecret | string | `""` | Name of an existing Secret containing `tokenKey`. When set, `token` above is ignored and the credential is injected as an env var and passed to tempo as the `-ingest.sasl-oauthbearer-token` CLI flag instead of being inlined into tempo.yaml. Recommended over setting `token` directly. |
| ingest.kafka.sasl.oauthbearer.extensions | object | `{}` | Optional map of additional OAuth extensions (string -> string). |
| ingest.kafka.sasl.oauthbearer.filePath | string | `""` | Path to a file containing a (rotating) OAuth token in JSON format. |
| ingest.kafka.sasl.oauthbearer.httpSocketPath | string | `""` | Path to a Unix domain socket that serves the OAuth token over HTTP. |
| ingest.kafka.sasl.oauthbearer.httpSocketTimeout | string | `""` | Timeout for fetching the token from httpSocketPath (e.g. "10s"). |
| ingest.kafka.sasl.oauthbearer.token | string | `""` | Static OAuth token. Ignored if `existingSecret` is set. Prefer `existingSecret` in production so the value is never inlined into tempo.yaml. |
| ingest.kafka.sasl.oauthbearer.tokenKey | string | `"token"` | Key in `existingSecret` containing the token. |
| ingest.kafka.sasl.oauthbearer.zid | string | `""` | Optional authorization ID. |
| ingest.kafka.sasl.password | string | `""` | Password for PLAIN and SCRAM-SHA-* mechanisms. Mutually exclusive with `existingSecret`. Prefer `existingSecret` in production so the value is never inlined into tempo.yaml. |
| ingest.kafka.sasl.passwordKey | string | `"password"` | Key in `existingSecret` containing the password. |
| ingest.kafka.sasl.username | string | `""` | Username for PLAIN and SCRAM-SHA-* mechanisms. Can be combined with `existingSecret` when only the password is stored in the Secret (e.g. Strimzi KafkaUser Secrets); `usernameKey` is then ignored. |
| ingest.kafka.sasl.usernameKey | string | `"username"` | Key in `existingSecret` containing the username. Ignored when `username` is set. |
| ingest.kafka.tls.caPath | string | `""` | Path to the CA certificate used to verify the broker. |
| ingest.kafka.tls.certPath | string | `""` | Path to the client certificate (for mTLS). |
| ingest.kafka.tls.enabled | bool | `false` | Enable TLS for the Kafka connection. |
| ingest.kafka.tls.insecureSkipVerify | bool | `false` | Skip broker certificate verification. Avoid in production. |
| ingest.kafka.tls.keyPath | string | `""` | Path to the client key (for mTLS). |
| ingest.kafka.tls.minVersion | string | `""` | Minimum TLS version (e.g. "VersionTLS12", "VersionTLS13"). |
| ingest.kafka.tls.serverName | string | `""` | Override the server name / SNI used during verification. |
| ingest.kafka.topic | string | `"tempo-traces"` | Kafka topic name for trace data |
| ingress.annotations | object | `{}` |  |
| ingress.enabled | bool | `false` | If you enable this, make sure to disable the gateway's ingress. |
| ingress.hosts[0] | string | `"tempo.example.com"` |  |
| ingress.paths.backend-scheduler[0].path | string | `"/status/backendscheduler"` |  |
| ingress.paths.distributor[0].path | string | `"/v1/traces"` |  |
| ingress.paths.distributor[0].port | int | `4318` |  |
| ingress.paths.distributor[1].path | string | `"/distributor/ring"` |  |
| ingress.paths.distributor[2].path | string | `"/live-store/ring"` |  |
| ingress.paths.distributor[3].path | string | `"/partition-ring"` |  |
| ingress.paths.distributor[4].path | string | `"/metrics-generator/ring"` |  |
| ingress.paths.distributor[5].path | string | `"/memberlist"` |  |
| ingress.paths.query-frontend[0].path | string | `"/api"` |  |
| kubectlImage.pullPolicy | string | `"IfNotPresent"` |  |
| kubectlImage.repository | string | `"alpine/kubectl"` |  |
| kubectlImage.tag | string | `"latest"` |  |
| license.contents | string | `"NOTAVALIDLICENSE"` |  |
| license.external | bool | `false` |  |
| license.secretName | string | `"{{ include \"tempo.resourceName\" (dict \"ctx\" . \"component\" \"license\") }}"` |  |
| liveStore.affinity | string | `"podAntiAffinity:\n  preferredDuringSchedulingIgnoredDuringExecution:\n    - weight: 100\n      podAffinityTerm:\n        labelSelector:\n          matchLabels:\n            {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"live-store\") | nindent 12 }}\n        topologyKey: kubernetes.io/hostname\n"` | Affinity for live-store pods. Passed through `tpl`. |
| liveStore.annotations | object | `{}` | Annotations for the live-store StatefulSet |
| liveStore.config | object | `{"ring":{"kvstore":{"store":"memberlist"}}}` | Extra live-store configuration. Merged verbatim into the `live_store:` config block. See https://grafana.com/docs/tempo/latest/configuration/#live-store for available fields. |
| liveStore.dnsConfig | object | `{}` | Pod DNS config for this component. Falls back to `defaults.dnsConfig`, then `tempo.dnsConfig`. |
| liveStore.enabled | bool | `true` | Enable the live-store. Requires ingest.kafka.address to be set. |
| liveStore.extraArgs | list | `[]` | Additional CLI args for the live-store |
| liveStore.extraContainers | list | `[]` | Containers to add to the live-store pods |
| liveStore.extraEnv | list | `[]` | Environment variables to add to the live-store pods |
| liveStore.extraEnvFrom | list | `[]` | Environment variables from secrets or configmaps to add to the live-store pods |
| liveStore.extraPorts | list | `[]` | Additional ports to expose on the live-store container |
| liveStore.extraVolumeMounts | list | `[]` | Extra volumes for live-store pods |
| liveStore.extraVolumes | list | `[]` | Extra volumes for live-store StatefulSet |
| liveStore.hostAliases | list | `[]` | hostAliases to add |
| liveStore.image.pullSecrets | list | `[]` | Optional list of imagePullSecrets. Overrides `tempo.image.pullSecrets` |
| liveStore.image.registry | string | `nil` | The Docker registry for the live-store image. Overrides `tempo.image.registry` |
| liveStore.image.repository | string | `nil` | Docker image repository for the live-store image. Overrides `tempo.image.repository` |
| liveStore.image.tag | string | `nil` | Docker image tag for the live-store image. Overrides `tempo.image.tag` |
| liveStore.initContainers | list | `[]` | Init containers to add to the live-store pod |
| liveStore.labels | object | `{}` | Labels for the live-store StatefulSet |
| liveStore.livenessProbe | object | `{}` | Liveness probe for live-store pods. Deep-merged over `tempo.livenessProbe`. |
| liveStore.maxUnavailable | int | `1` | Pod Disruption Budget maxUnavailable. With zone-aware replication the budget covers the live-stores of every zone together, because the same pod ordinal in two zones holds every owner of one partition. |
| liveStore.nodeSelector | object | `{}` | Node selector for live-store pods |
| liveStore.persistence | object | `{"annotations":{},"enableStatefulSetRecreationForSizeChange":false,"enabled":false,"inMemory":false,"labels":{},"size":"10Gi","storageClass":null}` | Persistence configuration for live-store |
| liveStore.persistence.annotations | object | `{}` | Annotations for live-store's persist volume claim |
| liveStore.persistence.enableStatefulSetRecreationForSizeChange | bool | `false` | Enable StatefulSetRecreation for changes to PVC size |
| liveStore.persistence.enabled | bool | `false` | Enable creating PVCs for the live-store data volume. The WAL and local blocks then survive a restart, so the live-store resumes from its committed Kafka offset (never further back than 2 x complete_block_timeout) instead of re-reading that whole window, as it must when it starts with no local data. |
| liveStore.persistence.inMemory | bool | `false` | use emptyDir with ramdisk instead of PVC. **Please note that all data in live-store will be lost on pod restart** |
| liveStore.persistence.labels | object | `{}` | Labels for live-store's persist volume claim |
| liveStore.persistence.size | string | `"10Gi"` | Size of persistent or memory disk |
| liveStore.persistence.storageClass | string | `nil` | Storage class to be used. If defined, storageClassName: <storageClass>. If set to "-", storageClassName: "", which disables dynamic provisioning. If empty or set to null, no storageClassName spec is set, choosing the default provisioner (gp2 on AWS, standard on GKE, AWS, and OpenStack). |
| liveStore.persistentVolumeClaimRetentionPolicy.enabled | bool | `false` | Enable Persistent volume retention policy for the live-store StatefulSet |
| liveStore.persistentVolumeClaimRetentionPolicy.whenDeleted | string | `"Retain"` | Volume retention behaviour when the StatefulSet is deleted |
| liveStore.persistentVolumeClaimRetentionPolicy.whenScaled | string | `"Retain"` | Volume retention behaviour when the StatefulSet replica count is reduced |
| liveStore.podAnnotations | object | `{}` | Annotations for live-store pods |
| liveStore.podDisruptionBudget | object | `{"annotations":{},"enabled":true,"unhealthyPodEvictionPolicy":""}` | Pod Disruption Budget configuration |
| liveStore.podDisruptionBudget.annotations | object | `{}` | Annotations for the live-store PodDisruptionBudget, or for the ZoneAwarePodDisruptionBudget when it takes over |
| liveStore.podDisruptionBudget.enabled | bool | `true` | Enable PodDisruptionBudget for live-store |
| liveStore.podDisruptionBudget.unhealthyPodEvictionPolicy | string | `""` | Set unhealthyPodEvictionPolicy for the live-store PodDisruptionBudget. Requires policy/v1. |
| liveStore.podLabels | object | `{}` | Labels for live-store pods |
| liveStore.priorityClassName | string | `nil` | The name of the PriorityClass for live-store pods |
| liveStore.readinessProbe | object | `{}` | Readiness probe for live-store pods. Deep-merged over `tempo.readinessProbe`. |
| liveStore.replicas | int | `3` | Number of replicas. Must equal the Kafka partition count. |
| liveStore.resources | object | `{}` | Resource requests and limits for the live-store |
| liveStore.service.annotations | object | `{}` | Annotations for live-store service |
| liveStore.startupProbe | object | `{}` | Startup probe for live-store pods. Deep-merged over `tempo.startupProbe`. |
| liveStore.statefulStrategy | object | `{"rollingUpdate":{"partition":0}}` | updateStrategy of the live-store StatefulSet |
| liveStore.terminationGracePeriodSeconds | int | `60` | Grace period to allow the live-store to shut down before being killed |
| liveStore.tolerations | list | `[]` | Tolerations for live-store pods |
| liveStore.topologySpreadConstraints | string | `"- maxSkew: 1\n  topologyKey: topology.kubernetes.io/zone\n  whenUnsatisfiable: ScheduleAnyway\n  labelSelector:\n    matchLabels:\n      {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"live-store\") | nindent 6 }}\n"` | topologySpread for live-store pods. Passed through `tpl`. |
| liveStore.walEmptyDir | object | `{}` | Spec for the `data` volume when persistence is disabled. By default an empty `emptyDir: {}`; set e.g. `sizeLimit` or `medium: Memory` as needed. |
| liveStore.zoneAwareReplication.enabled | bool | `false` | Enable zone-aware replication for the live-store |
| liveStore.zoneAwareReplication.maxUnavailable | int | `25` | Maximum number of live-stores the rollout-operator restarts at the same time inside one zone. The rollout-operator always moves one zone at a time. A zone with fewer live-stores than this restarts as a whole, which the read quorum of 1 covers, at the cost of the read capacity of that zone. |
| liveStore.zoneAwareReplication.noDownscale | bool | `false` | Reject every scale-down of the live-stores. The live-store count must match the Kafka partition count, so an accidental scale-down drops the recent-read tier of the partitions that go away. Needs the rollout-operator webhooks. Cannot be combined with `prepareDownscale.enabled`. |
| liveStore.zoneAwareReplication.podDisruptionBudget.crossZoneEvictionDelay | string | `nil` | Minimum time after a live-store becomes ready before another owner of the same partition may be evicted. A Go duration, so days are not a unit. Set this when the live-stores run with the default `readiness-target-lag` of 0, because a live-store then reports ready while it still replays its partition. |
| liveStore.zoneAwareReplication.podDisruptionBudget.enabled | bool | `true` | Guard the evictions with a ZoneAwarePodDisruptionBudget. Set to false to keep a single native PodDisruptionBudget over all zones instead. |
| liveStore.zoneAwareReplication.podDisruptionBudget.maxUnavailable | int | `1` | Live-stores of one partition that may be unavailable at the same time, counted over every zone. 1 keeps a partition served through any single voluntary eviction. 0 rejects every voluntary eviction. |
| liveStore.zoneAwareReplication.podDisruptionBudget.podNamePartitionRegex | string | `".*-([0-9]+)"` | Regular expression that returns the partition of a live-store from its pod name. The rollout-operator anchors it with `^` and `$`, so it must match the whole name. The default reads the pod ordinal, which is the Kafka partition, and holds for any zone name. |
| liveStore.zoneAwareReplication.podDisruptionBudget.podNameRegexGroup | string | `nil` | Capture group of the partition. Only needed when `podNamePartitionRegex` holds more than one group. |
| liveStore.zoneAwareReplication.prepareDownscale.enabled | bool | `false` | Enable the coordinated scale-down |
| liveStore.zoneAwareReplication.prepareDownscale.httpPath | string | `"live-store/prepare-partition-downscale"` | Endpoint the webhook calls on every live-store that goes away. Must accept a POST while the partition is still ACTIVE. `live-store/prepare-downscale` does not: it answers 409 until the partition is INACTIVE, so it needs the delayed-downscale mechanism of the rollout-operator, which this chart does not configure. |
| liveStore.zoneAwareReplication.prepareDownscale.minTimeBetweenZonesDownscale | string | `"12h"` | Minimum time between the scale-down of two zones. Must be longer than the period a live-store still serves recent traces, because the last zone to go down takes the last owner of the retired partitions with it. |
| liveStore.zoneAwareReplication.rolloutOperatorManagedExternally | bool | `false` | Set to true when a rollout-operator already runs in this namespace and is not installed by this chart. Skips the `rollout_operator.enabled` check. |
| liveStore.zoneAwareReplication.topologyKey | string | `nil` | Topology key of the failure domain. When set, the live-stores of one zone never share a domain with the live-stores of another zone. The cluster must hold at least as many domains as there are zones, otherwise the extra zones stay unschedulable. With neither this nor a `nodeSelector` on every zone, the zones still give separate pods and one partition owner each, but two zones can share a failure domain. |
| liveStore.zoneAwareReplication.zones | list | `[{"annotations":{},"extraAffinity":{},"name":"zone-a","nodeSelector":null,"podAnnotations":{}},{"annotations":{},"extraAffinity":{},"name":"zone-b","nodeSelector":null,"podAnnotations":{}}]` | Zones to deploy. At least 2 zones are required. Every zone runs `liveStore.replicas` live-stores. A zone name must be a DNS label: it becomes a StatefulSet name suffix and the value of the zone label. |
| liveStore.zoneAwareReplication.zones[0].annotations | object | `{}` | Extra annotations for the StatefulSet of this zone |
| liveStore.zoneAwareReplication.zones[0].extraAffinity | object | `{}` | Extra affinity for the live-stores of this zone. Merged on top of `liveStore.affinity`. The zone anti-affinity of `topologyKey` overwrites a `podAntiAffinity` here. |
| liveStore.zoneAwareReplication.zones[0].nodeSelector | string | `nil` | Node selector for the live-stores of this zone. Merged on top of `liveStore.nodeSelector`, or of `defaults.nodeSelector`. |
| liveStore.zoneAwareReplication.zones[0].podAnnotations | object | `{}` | Extra annotations for the pods of this zone |
| memberlist | object | `{"abort_if_cluster_join_fails":false,"bind_addr":[],"bind_port":7946,"cluster_label":"{{ .Release.Name }}.{{ .Release.Namespace }}","gossip_interval":"1s","gossip_nodes":2,"gossip_to_dead_nodes_time":"30s","leave_timeout":"5s","left_ingesters_timeout":"5m","max_join_backoff":"1m","max_join_retries":10,"min_join_backoff":"1s","node_name":"","packet_dial_timeout":"5s","packet_write_timeout":"5s","pull_push_interval":"30s","randomize_node_name":true,"rejoin_interval":"0s","retransmit_factor":2,"stream_timeout":"10s"}` | Memberlist configuration. Please refer to https://grafana.com/docs/tempo/latest/configuration/#memberlist |
| memcached.affinity | string | Hard node and soft zone anti-affinity | Affinity for memcached pods. Passed through `tpl` and, thus, to be configured as string |
| memcached.allocatedCPU | string | `"500m"` | CPU request, in cores or millicores, for derived `resources`. False omits it |
| memcached.allocatedMemory | int | `1024` | Memory for cached items in MB, passed as `-m` (memcached's own default is 64). Also sizes `resources` with `deriveResources`. False omits the flag |
| memcached.connectionLimit | int | `4096` | Maximum simultaneous connections, passed as `-c` (memcached's own default is 1024). False omits the flag |
| memcached.consistentHash | bool | `true` | Enable consistent hashing for cache |
| memcached.deriveResources | bool | `false` | Derive `resources` from `allocatedMemory` and `allocatedCPU` when `resources` is empty, as the loki chart does by default |
| memcached.enabled | bool | `true` | Specified whether the memcached cachce should be enabled |
| memcached.extraArgs | list | `[]` | Additional CLI args for memcached. The sizing flags -m, -I and -c are rejected here, use the keys above |
| memcached.extraContainers | list | `[]` | Containers to add to the memcached pods |
| memcached.extraEnv | list | `[]` | Environment variables to add to memcached pods |
| memcached.extraEnvFrom | list | `[]` | Environment variables from secrets or configmaps to add to memcached pods |
| memcached.extraVolumeMounts | list | `[]` | Extra volumes for memcached pods |
| memcached.extraVolumes | list | `[]` | Extra volumes for memcached statefulSet |
| memcached.host | string | `"memcached"` |  |
| memcached.image.pullPolicy | string | `"IfNotPresent"` | Memcached Docker image pull policy |
| memcached.image.pullSecrets | list | `[]` | Optional list of imagePullSecrets. Overrides `global.image.pullSecrets` |
| memcached.image.registry | string | `nil` | The Docker registry for the Memcached image. Overrides `global.image.registry` |
| memcached.image.repository | string | `"memcached"` | Memcached Docker image repository |
| memcached.image.tag | string | `"1.6.45-alpine"` | Memcached Docker image tag |
| memcached.initContainers | list | `[]` | Init containers for the memcached pod |
| memcached.livenessProbe | object | `{"failureThreshold":6,"initialDelaySeconds":30,"periodSeconds":10,"successThreshold":1,"timeoutSeconds":5}` | configuration for liveness probe for memcached statefulset |
| memcached.maxItemMemory | int | `5` | Maximum item size in MB, passed as `-I` and as Tempo's `max_item_size` (memcached's own default is 1). A whole number, at most half of allocatedMemory. False omits both |
| memcached.maxUnavailable | int | `1` | Pod Disruption Budget maxUnavailable |
| memcached.podAnnotations | object | `{}` | Annotations for memcached pods |
| memcached.podDisruptionBudget | object | `{"enabled":true,"unhealthyPodEvictionPolicy":""}` | Pod Disruption Budget configuration |
| memcached.podDisruptionBudget.enabled | bool | `true` | Enable PodDisruptionBudget for memcached |
| memcached.podDisruptionBudget.unhealthyPodEvictionPolicy | string | `""` | Set unhealthyPodEvictionPolicy for the memcached PodDisruptionBudget. Requires policy/v1. |
| memcached.podLabels | object | `{}` | Labels for memcached pods |
| memcached.readinessProbe | object | `{"failureThreshold":6,"initialDelaySeconds":5,"periodSeconds":5,"successThreshold":1,"tcpSocket":{"port":"client"},"timeoutSeconds":3}` | configuration for readiness probe for memcached statefulset |
| memcached.replicas | int | `1` |  |
| memcached.resources | object | `{}` | Resource requests and limits for memcached. When empty and `deriveResources` is true, derived as in the loki chart: memory request and limit of round(1.2 * allocatedMemory)Mi and a CPU request of `allocatedCPU` |
| memcached.service.annotations | object | `{}` | Annotations for memcached service |
| memcached.timeout | string | `"500ms"` | Timeout for cache operations |
| memcached.tolerations | list | `[]` | Toleration for memcached pods |
| memcached.topologySpreadConstraints | string | Defaults to allow skew no more than 1 node per AZ | topologySpread for memcached pods. Passed through `tpl` and, thus, to be configured as string |
| memcachedBloom | object | `{"affinity":"podAntiAffinity:\n  requiredDuringSchedulingIgnoredDuringExecution:\n    - labelSelector:\n        matchLabels:\n          {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"memcached-bloom\") | nindent 10 }}\n      topologyKey: kubernetes.io/hostname\n  preferredDuringSchedulingIgnoredDuringExecution:\n    - weight: 100\n      podAffinityTerm:\n        labelSelector:\n          matchLabels:\n            {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"memcached-bloom\") | nindent 12 }}\n        topologyKey: topology.kubernetes.io/zone\n","allocatedCPU":"500m","allocatedMemory":1024,"annotations":{},"connectionLimit":4096,"consistentHash":true,"deriveResources":false,"enabled":false,"extraArgs":[],"extraContainers":[],"extraEnv":[],"extraEnvFrom":[],"extraVolumeMounts":[],"extraVolumes":[],"initContainers":[],"livenessProbe":{"failureThreshold":6,"initialDelaySeconds":30,"periodSeconds":10,"successThreshold":1,"timeoutSeconds":5},"maxItemMemory":5,"maxUnavailable":1,"podAnnotations":{},"podDisruptionBudget":{"enabled":true,"unhealthyPodEvictionPolicy":""},"podLabels":{},"readinessProbe":{"failureThreshold":6,"initialDelaySeconds":5,"periodSeconds":5,"successThreshold":1,"tcpSocket":{"port":"client"},"timeoutSeconds":3},"replicas":1,"resources":{},"service":{"annotations":{}},"timeout":"500ms","tolerations":[],"topologySpreadConstraints":"- maxSkew: 1\n  topologyKey: topology.kubernetes.io/zone\n  whenUnsatisfiable: ScheduleAnyway\n  labelSelector:\n    matchLabels:\n      {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"memcached-bloom\") | nindent 6 }}\n"}` | Configuration for a dedicated memcached cluster for the bloom cache role. When enabled, bloom cache is served by its own memcached StatefulSet. Image is shared with the main `memcached` section. |
| memcachedBloom.affinity | string | Hard node and soft zone anti-affinity | Affinity for memcached-bloom pods. Passed through `tpl` and, thus, to be configured as string |
| memcachedBloom.allocatedCPU | string | `"500m"` | CPU request, in cores or millicores, for derived `resources`. False omits it |
| memcachedBloom.allocatedMemory | int | `1024` | Memory for cached items in MB, passed as `-m` (memcached's own default is 64). Also sizes `resources` with `deriveResources`. False omits the flag |
| memcachedBloom.annotations | object | `{}` | Annotations for the memcached-bloom StatefulSet |
| memcachedBloom.connectionLimit | int | `4096` | Maximum simultaneous connections, passed as `-c` (memcached's own default is 1024). False omits the flag |
| memcachedBloom.consistentHash | bool | `true` | Enable consistent hashing for bloom cache |
| memcachedBloom.deriveResources | bool | `false` | Derive `resources` from `allocatedMemory` and `allocatedCPU` when `resources` is empty, as the loki chart does by default |
| memcachedBloom.enabled | bool | `false` | Enable a dedicated memcached cluster for the bloom cache role |
| memcachedBloom.extraArgs | list | `[]` | Additional CLI args for memcached. The sizing flags -m, -I and -c are rejected here, use the keys above |
| memcachedBloom.extraContainers | list | `[]` | Containers to add to the memcached-bloom pods |
| memcachedBloom.extraEnv | list | `[]` | Environment variables to add to memcached-bloom pods |
| memcachedBloom.extraEnvFrom | list | `[]` | Environment variables from secrets or configmaps to add to memcached-bloom pods |
| memcachedBloom.extraVolumeMounts | list | `[]` | Extra volume mounts for memcached-bloom pods |
| memcachedBloom.extraVolumes | list | `[]` | Extra volumes for memcached-bloom StatefulSet |
| memcachedBloom.initContainers | list | `[]` | Init containers for the memcached-bloom pod |
| memcachedBloom.livenessProbe | object | `{"failureThreshold":6,"initialDelaySeconds":30,"periodSeconds":10,"successThreshold":1,"timeoutSeconds":5}` | configuration for liveness probe for memcached-bloom statefulset |
| memcachedBloom.maxItemMemory | int | `5` | Maximum item size in MB, passed as `-I` and as Tempo's `max_item_size` (memcached's own default is 1). A whole number, at most half of allocatedMemory. False omits both |
| memcachedBloom.maxUnavailable | int | `1` | Pod Disruption Budget maxUnavailable |
| memcachedBloom.podAnnotations | object | `{}` | Annotations for memcached-bloom pods |
| memcachedBloom.podDisruptionBudget | object | `{"enabled":true,"unhealthyPodEvictionPolicy":""}` | Pod Disruption Budget configuration |
| memcachedBloom.podDisruptionBudget.enabled | bool | `true` | Enable PodDisruptionBudget for memcached-bloom |
| memcachedBloom.podDisruptionBudget.unhealthyPodEvictionPolicy | string | `""` | Set unhealthyPodEvictionPolicy for the memcached-bloom PodDisruptionBudget. Requires Kubernetes 1.27+. |
| memcachedBloom.podLabels | object | `{}` | Labels for memcached-bloom pods |
| memcachedBloom.readinessProbe | object | `{"failureThreshold":6,"initialDelaySeconds":5,"periodSeconds":5,"successThreshold":1,"tcpSocket":{"port":"client"},"timeoutSeconds":3}` | configuration for readiness probe for memcached-bloom statefulset |
| memcachedBloom.replicas | int | `1` | Number of replicas for the bloom memcached StatefulSet |
| memcachedBloom.resources | object | `{}` | Resource requests and limits for memcached-bloom. When empty and `deriveResources` is true, derived as in the loki chart: memory request and limit of round(1.2 * allocatedMemory)Mi and a CPU request of `allocatedCPU` |
| memcachedBloom.service.annotations | object | `{}` | Annotations for memcached-bloom service |
| memcachedBloom.timeout | string | `"500ms"` | Timeout for bloom cache operations |
| memcachedBloom.tolerations | list | `[]` | Tolerations for memcached-bloom pods |
| memcachedBloom.topologySpreadConstraints | string | Defaults to allow skew no more than 1 node per AZ | topologySpread for memcached-bloom pods. Passed through `tpl` and, thus, to be configured as string |
| memcachedExporter.enabled | bool | `false` | Specifies whether the Memcached Exporter should be enabled |
| memcachedExporter.extraArgs | list | `[]` | Additional CLI args for the memcached exporter |
| memcachedExporter.hostAliases | list | `[]` | hostAliases to add |
| memcachedExporter.image.pullPolicy | string | `"IfNotPresent"` | Memcached Exporter Docker image pull policy |
| memcachedExporter.image.pullSecrets | list | `[]` | Optional list of imagePullSecrets. Overrides `global.image.pullSecrets` |
| memcachedExporter.image.registry | string | `nil` | The Docker registry for the Memcached Exporter image. Overrides `global.image.registry` |
| memcachedExporter.image.repository | string | `"prom/memcached-exporter"` | Memcached Exporter Docker image repository |
| memcachedExporter.image.tag | string | `"v0.18.0"` | Memcached Exporter Docker image tag |
| memcachedExporter.livenessProbe | object | `{"failureThreshold":3,"httpGet":{"path":"/metrics","port":"http-metrics"},"initialDelaySeconds":30,"periodSeconds":10,"timeoutSeconds":5}` | Liveness probe for the memcached exporter container. Set `enabled: false` to disable it. |
| memcachedExporter.readinessProbe | object | `{"failureThreshold":3,"httpGet":{"path":"/metrics","port":"http-metrics"},"initialDelaySeconds":5,"periodSeconds":5,"timeoutSeconds":3}` | Readiness probe for the memcached exporter container. Set `enabled: false` to disable it. |
| memcachedExporter.resources | object | `{}` |  |
| memcachedFrontendSearch | object | `{"affinity":"podAntiAffinity:\n  requiredDuringSchedulingIgnoredDuringExecution:\n    - labelSelector:\n        matchLabels:\n          {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"memcached-frontend-search\") | nindent 10 }}\n      topologyKey: kubernetes.io/hostname\n  preferredDuringSchedulingIgnoredDuringExecution:\n    - weight: 100\n      podAffinityTerm:\n        labelSelector:\n          matchLabels:\n            {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"memcached-frontend-search\") | nindent 12 }}\n        topologyKey: topology.kubernetes.io/zone\n","allocatedCPU":"500m","allocatedMemory":1024,"annotations":{},"connectionLimit":4096,"consistentHash":true,"deriveResources":false,"enabled":false,"extraArgs":[],"extraContainers":[],"extraEnv":[],"extraEnvFrom":[],"extraVolumeMounts":[],"extraVolumes":[],"initContainers":[],"livenessProbe":{"failureThreshold":6,"initialDelaySeconds":30,"periodSeconds":10,"successThreshold":1,"timeoutSeconds":5},"maxItemMemory":5,"maxUnavailable":1,"podAnnotations":{},"podDisruptionBudget":{"enabled":true,"unhealthyPodEvictionPolicy":""},"podLabels":{},"readinessProbe":{"failureThreshold":6,"initialDelaySeconds":5,"periodSeconds":5,"successThreshold":1,"tcpSocket":{"port":"client"},"timeoutSeconds":3},"replicas":1,"resources":{},"service":{"annotations":{}},"timeout":"500ms","tolerations":[],"topologySpreadConstraints":"- maxSkew: 1\n  topologyKey: topology.kubernetes.io/zone\n  whenUnsatisfiable: ScheduleAnyway\n  labelSelector:\n    matchLabels:\n      {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"memcached-frontend-search\") | nindent 6 }}\n"}` | Configuration for a dedicated memcached cluster for the frontend-search cache role. When enabled, frontend-search cache is served by its own memcached StatefulSet. Image is shared with the main `memcached` section. |
| memcachedFrontendSearch.affinity | string | Hard node and soft zone anti-affinity | Affinity for memcached-frontend-search pods. Passed through `tpl` and, thus, to be configured as string |
| memcachedFrontendSearch.allocatedCPU | string | `"500m"` | CPU request, in cores or millicores, for derived `resources`. False omits it |
| memcachedFrontendSearch.allocatedMemory | int | `1024` | Memory for cached items in MB, passed as `-m` (memcached's own default is 64). Also sizes `resources` with `deriveResources`. False omits the flag |
| memcachedFrontendSearch.annotations | object | `{}` | Annotations for the memcached-frontend-search StatefulSet |
| memcachedFrontendSearch.connectionLimit | int | `4096` | Maximum simultaneous connections, passed as `-c` (memcached's own default is 1024). False omits the flag |
| memcachedFrontendSearch.consistentHash | bool | `true` | Enable consistent hashing for frontend-search cache |
| memcachedFrontendSearch.deriveResources | bool | `false` | Derive `resources` from `allocatedMemory` and `allocatedCPU` when `resources` is empty, as the loki chart does by default |
| memcachedFrontendSearch.enabled | bool | `false` | Enable a dedicated memcached cluster for the frontend-search cache role |
| memcachedFrontendSearch.extraArgs | list | `[]` | Additional CLI args for memcached. The sizing flags -m, -I and -c are rejected here, use the keys above |
| memcachedFrontendSearch.extraContainers | list | `[]` | Containers to add to the memcached-frontend-search pods |
| memcachedFrontendSearch.extraEnv | list | `[]` | Environment variables to add to memcached-frontend-search pods |
| memcachedFrontendSearch.extraEnvFrom | list | `[]` | Environment variables from secrets or configmaps to add to memcached-frontend-search pods |
| memcachedFrontendSearch.extraVolumeMounts | list | `[]` | Extra volume mounts for memcached-frontend-search pods |
| memcachedFrontendSearch.extraVolumes | list | `[]` | Extra volumes for memcached-frontend-search StatefulSet |
| memcachedFrontendSearch.initContainers | list | `[]` | Init containers for the memcached-frontend-search pod |
| memcachedFrontendSearch.livenessProbe | object | `{"failureThreshold":6,"initialDelaySeconds":30,"periodSeconds":10,"successThreshold":1,"timeoutSeconds":5}` | configuration for liveness probe for memcached-frontend-search statefulset |
| memcachedFrontendSearch.maxItemMemory | int | `5` | Maximum item size in MB, passed as `-I` and as Tempo's `max_item_size` (memcached's own default is 1). A whole number, at most half of allocatedMemory. False omits both |
| memcachedFrontendSearch.maxUnavailable | int | `1` | Pod Disruption Budget maxUnavailable |
| memcachedFrontendSearch.podAnnotations | object | `{}` | Annotations for memcached-frontend-search pods |
| memcachedFrontendSearch.podDisruptionBudget | object | `{"enabled":true,"unhealthyPodEvictionPolicy":""}` | Pod Disruption Budget configuration |
| memcachedFrontendSearch.podDisruptionBudget.enabled | bool | `true` | Enable PodDisruptionBudget for memcached-frontend-search |
| memcachedFrontendSearch.podDisruptionBudget.unhealthyPodEvictionPolicy | string | `""` | Set unhealthyPodEvictionPolicy for the memcached-frontend-search PodDisruptionBudget. Requires Kubernetes 1.27+. |
| memcachedFrontendSearch.podLabels | object | `{}` | Labels for memcached-frontend-search pods |
| memcachedFrontendSearch.readinessProbe | object | `{"failureThreshold":6,"initialDelaySeconds":5,"periodSeconds":5,"successThreshold":1,"tcpSocket":{"port":"client"},"timeoutSeconds":3}` | configuration for readiness probe for memcached-frontend-search statefulset |
| memcachedFrontendSearch.replicas | int | `1` | Number of replicas for the frontend-search memcached StatefulSet |
| memcachedFrontendSearch.resources | object | `{}` | Resource requests and limits for memcached-frontend-search. When empty and `deriveResources` is true, derived as in the loki chart: memory request and limit of round(1.2 * allocatedMemory)Mi and a CPU request of `allocatedCPU` |
| memcachedFrontendSearch.service.annotations | object | `{}` | Annotations for memcached-frontend-search service |
| memcachedFrontendSearch.timeout | string | `"500ms"` | Timeout for frontend-search cache operations |
| memcachedFrontendSearch.tolerations | list | `[]` | Tolerations for memcached-frontend-search pods |
| memcachedFrontendSearch.topologySpreadConstraints | string | Defaults to allow skew no more than 1 node per AZ | topologySpread for memcached-frontend-search pods. Passed through `tpl` and, thus, to be configured as string |
| memcachedParquetFooter | object | `{"affinity":"podAntiAffinity:\n  requiredDuringSchedulingIgnoredDuringExecution:\n    - labelSelector:\n        matchLabels:\n          {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"memcached-parquet-footer\") | nindent 10 }}\n      topologyKey: kubernetes.io/hostname\n  preferredDuringSchedulingIgnoredDuringExecution:\n    - weight: 100\n      podAffinityTerm:\n        labelSelector:\n          matchLabels:\n            {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"memcached-parquet-footer\") | nindent 12 }}\n        topologyKey: topology.kubernetes.io/zone\n","allocatedCPU":"500m","allocatedMemory":1024,"annotations":{},"connectionLimit":4096,"consistentHash":true,"deriveResources":false,"enabled":false,"extraArgs":[],"extraContainers":[],"extraEnv":[],"extraEnvFrom":[],"extraVolumeMounts":[],"extraVolumes":[],"initContainers":[],"livenessProbe":{"failureThreshold":6,"initialDelaySeconds":30,"periodSeconds":10,"successThreshold":1,"timeoutSeconds":5},"maxItemMemory":5,"maxUnavailable":1,"podAnnotations":{},"podDisruptionBudget":{"enabled":true,"unhealthyPodEvictionPolicy":""},"podLabels":{},"readinessProbe":{"failureThreshold":6,"initialDelaySeconds":5,"periodSeconds":5,"successThreshold":1,"tcpSocket":{"port":"client"},"timeoutSeconds":3},"replicas":1,"resources":{},"service":{"annotations":{}},"timeout":"500ms","tolerations":[],"topologySpreadConstraints":"- maxSkew: 1\n  topologyKey: topology.kubernetes.io/zone\n  whenUnsatisfiable: ScheduleAnyway\n  labelSelector:\n    matchLabels:\n      {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"memcached-parquet-footer\") | nindent 6 }}\n"}` | Configuration for a dedicated memcached cluster for the parquet-footer cache role. When enabled, parquet-footer cache is served by its own memcached StatefulSet. Image is shared with the main `memcached` section. |
| memcachedParquetFooter.affinity | string | Hard node and soft zone anti-affinity | Affinity for memcached-parquet-footer pods. Passed through `tpl` and, thus, to be configured as string |
| memcachedParquetFooter.allocatedCPU | string | `"500m"` | CPU request, in cores or millicores, for derived `resources`. False omits it |
| memcachedParquetFooter.allocatedMemory | int | `1024` | Memory for cached items in MB, passed as `-m` (memcached's own default is 64). Also sizes `resources` with `deriveResources`. False omits the flag |
| memcachedParquetFooter.annotations | object | `{}` | Annotations for the memcached-parquet-footer StatefulSet |
| memcachedParquetFooter.connectionLimit | int | `4096` | Maximum simultaneous connections, passed as `-c` (memcached's own default is 1024). False omits the flag |
| memcachedParquetFooter.consistentHash | bool | `true` | Enable consistent hashing for parquet-footer cache |
| memcachedParquetFooter.deriveResources | bool | `false` | Derive `resources` from `allocatedMemory` and `allocatedCPU` when `resources` is empty, as the loki chart does by default |
| memcachedParquetFooter.enabled | bool | `false` | Enable a dedicated memcached cluster for the parquet-footer cache role |
| memcachedParquetFooter.extraArgs | list | `[]` | Additional CLI args for memcached. The sizing flags -m, -I and -c are rejected here, use the keys above |
| memcachedParquetFooter.extraContainers | list | `[]` | Containers to add to the memcached-parquet-footer pods |
| memcachedParquetFooter.extraEnv | list | `[]` | Environment variables to add to memcached-parquet-footer pods |
| memcachedParquetFooter.extraEnvFrom | list | `[]` | Environment variables from secrets or configmaps to add to memcached-parquet-footer pods |
| memcachedParquetFooter.extraVolumeMounts | list | `[]` | Extra volume mounts for memcached-parquet-footer pods |
| memcachedParquetFooter.extraVolumes | list | `[]` | Extra volumes for memcached-parquet-footer StatefulSet |
| memcachedParquetFooter.initContainers | list | `[]` | Init containers for the memcached-parquet-footer pod |
| memcachedParquetFooter.livenessProbe | object | `{"failureThreshold":6,"initialDelaySeconds":30,"periodSeconds":10,"successThreshold":1,"timeoutSeconds":5}` | configuration for liveness probe for memcached-parquet-footer statefulset |
| memcachedParquetFooter.maxItemMemory | int | `5` | Maximum item size in MB, passed as `-I` and as Tempo's `max_item_size` (memcached's own default is 1). A whole number, at most half of allocatedMemory. False omits both |
| memcachedParquetFooter.maxUnavailable | int | `1` | Pod Disruption Budget maxUnavailable |
| memcachedParquetFooter.podAnnotations | object | `{}` | Annotations for memcached-parquet-footer pods |
| memcachedParquetFooter.podDisruptionBudget | object | `{"enabled":true,"unhealthyPodEvictionPolicy":""}` | Pod Disruption Budget configuration |
| memcachedParquetFooter.podDisruptionBudget.enabled | bool | `true` | Enable PodDisruptionBudget for memcached-parquet-footer |
| memcachedParquetFooter.podDisruptionBudget.unhealthyPodEvictionPolicy | string | `""` | Set unhealthyPodEvictionPolicy for the memcached-parquet-footer PodDisruptionBudget. Requires Kubernetes 1.27+. |
| memcachedParquetFooter.podLabels | object | `{}` | Labels for memcached-parquet-footer pods |
| memcachedParquetFooter.readinessProbe | object | `{"failureThreshold":6,"initialDelaySeconds":5,"periodSeconds":5,"successThreshold":1,"tcpSocket":{"port":"client"},"timeoutSeconds":3}` | configuration for readiness probe for memcached-parquet-footer statefulset |
| memcachedParquetFooter.replicas | int | `1` | Number of replicas for the parquet-footer memcached StatefulSet |
| memcachedParquetFooter.resources | object | `{}` | Resource requests and limits for memcached-parquet-footer. When empty and `deriveResources` is true, derived as in the loki chart: memory request and limit of round(1.2 * allocatedMemory)Mi and a CPU request of `allocatedCPU` |
| memcachedParquetFooter.service.annotations | object | `{}` | Annotations for memcached-parquet-footer service |
| memcachedParquetFooter.timeout | string | `"500ms"` | Timeout for parquet-footer cache operations |
| memcachedParquetFooter.tolerations | list | `[]` | Tolerations for memcached-parquet-footer pods |
| memcachedParquetFooter.topologySpreadConstraints | string | Defaults to allow skew no more than 1 node per AZ | topologySpread for memcached-parquet-footer pods. Passed through `tpl` and, thus, to be configured as string |
| memcachedParquetPage | object | `{"affinity":"podAntiAffinity:\n  requiredDuringSchedulingIgnoredDuringExecution:\n    - labelSelector:\n        matchLabels:\n          {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"memcached-parquet-page\") | nindent 10 }}\n      topologyKey: kubernetes.io/hostname\n  preferredDuringSchedulingIgnoredDuringExecution:\n    - weight: 100\n      podAffinityTerm:\n        labelSelector:\n          matchLabels:\n            {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"memcached-parquet-page\") | nindent 12 }}\n        topologyKey: topology.kubernetes.io/zone\n","allocatedCPU":"500m","allocatedMemory":1024,"annotations":{},"connectionLimit":4096,"consistentHash":true,"deriveResources":false,"enabled":false,"extraArgs":[],"extraContainers":[],"extraEnv":[],"extraEnvFrom":[],"extraVolumeMounts":[],"extraVolumes":[],"initContainers":[],"livenessProbe":{"failureThreshold":6,"initialDelaySeconds":30,"periodSeconds":10,"successThreshold":1,"timeoutSeconds":5},"maxItemMemory":5,"maxUnavailable":1,"podAnnotations":{},"podDisruptionBudget":{"enabled":true,"unhealthyPodEvictionPolicy":""},"podLabels":{},"readinessProbe":{"failureThreshold":6,"initialDelaySeconds":5,"periodSeconds":5,"successThreshold":1,"tcpSocket":{"port":"client"},"timeoutSeconds":3},"replicas":1,"resources":{},"service":{"annotations":{}},"timeout":"500ms","tolerations":[],"topologySpreadConstraints":"- maxSkew: 1\n  topologyKey: topology.kubernetes.io/zone\n  whenUnsatisfiable: ScheduleAnyway\n  labelSelector:\n    matchLabels:\n      {{- include \"tempo.selectorLabels\" (dict \"ctx\" . \"component\" \"memcached-parquet-page\") | nindent 6 }}\n"}` | Configuration for a dedicated memcached cluster for the parquet-page cache role. When enabled, parquet-page cache is served by its own memcached StatefulSet. Image is shared with the main `memcached` section. Unlike the other roles, parquet-page never falls back to the shared cluster: pages are only cached when this section is enabled. Tempo caches every backend read up to `storage.trace.search.read_buffer_size_bytes` (1 MiB by default) under this role, so pages are much larger and far more numerous than footers or blooms. |
| memcachedParquetPage.affinity | string | Hard node and soft zone anti-affinity | Affinity for memcached-parquet-page pods. Passed through `tpl` and, thus, to be configured as string |
| memcachedParquetPage.allocatedCPU | string | `"500m"` | CPU request, in cores or millicores, for derived `resources`. False omits it |
| memcachedParquetPage.allocatedMemory | int | `1024` | Memory for cached items in MB, passed as `-m` (memcached's own default is 64). Also sizes `resources` with `deriveResources`. False omits the flag |
| memcachedParquetPage.annotations | object | `{}` | Annotations for the memcached-parquet-page StatefulSet |
| memcachedParquetPage.connectionLimit | int | `4096` | Maximum simultaneous connections, passed as `-c` (memcached's own default is 1024). False omits the flag |
| memcachedParquetPage.consistentHash | bool | `true` | Enable consistent hashing for parquet-page cache |
| memcachedParquetPage.deriveResources | bool | `false` | Derive `resources` from `allocatedMemory` and `allocatedCPU` when `resources` is empty, as the loki chart does by default |
| memcachedParquetPage.enabled | bool | `false` | Enable a dedicated memcached cluster for the parquet-page cache role |
| memcachedParquetPage.extraArgs | list | `[]` | Additional CLI args for memcached. The sizing flags -m, -I and -c are rejected here, use the keys above |
| memcachedParquetPage.extraContainers | list | `[]` | Containers to add to the memcached-parquet-page pods |
| memcachedParquetPage.extraEnv | list | `[]` | Environment variables to add to memcached-parquet-page pods |
| memcachedParquetPage.extraEnvFrom | list | `[]` | Environment variables from secrets or configmaps to add to memcached-parquet-page pods |
| memcachedParquetPage.extraVolumeMounts | list | `[]` | Extra volume mounts for memcached-parquet-page pods |
| memcachedParquetPage.extraVolumes | list | `[]` | Extra volumes for memcached-parquet-page StatefulSet |
| memcachedParquetPage.initContainers | list | `[]` | Init containers for the memcached-parquet-page pod |
| memcachedParquetPage.livenessProbe | object | `{"failureThreshold":6,"initialDelaySeconds":30,"periodSeconds":10,"successThreshold":1,"timeoutSeconds":5}` | configuration for liveness probe for memcached-parquet-page statefulset |
| memcachedParquetPage.maxItemMemory | int | `5` | Maximum item size in MB, passed as `-I` and as Tempo's `max_item_size` (memcached's own default is 1). A whole number, at most half of allocatedMemory. False omits both |
| memcachedParquetPage.maxUnavailable | int | `1` | Pod Disruption Budget maxUnavailable |
| memcachedParquetPage.podAnnotations | object | `{}` | Annotations for memcached-parquet-page pods |
| memcachedParquetPage.podDisruptionBudget | object | `{"enabled":true,"unhealthyPodEvictionPolicy":""}` | Pod Disruption Budget configuration |
| memcachedParquetPage.podDisruptionBudget.enabled | bool | `true` | Enable PodDisruptionBudget for memcached-parquet-page |
| memcachedParquetPage.podDisruptionBudget.unhealthyPodEvictionPolicy | string | `""` | Set unhealthyPodEvictionPolicy for the memcached-parquet-page PodDisruptionBudget. Requires Kubernetes 1.27+. |
| memcachedParquetPage.podLabels | object | `{}` | Labels for memcached-parquet-page pods |
| memcachedParquetPage.readinessProbe | object | `{"failureThreshold":6,"initialDelaySeconds":5,"periodSeconds":5,"successThreshold":1,"tcpSocket":{"port":"client"},"timeoutSeconds":3}` | configuration for readiness probe for memcached-parquet-page statefulset |
| memcachedParquetPage.replicas | int | `1` | Number of replicas for the parquet-page memcached StatefulSet |
| memcachedParquetPage.resources | object | `{}` | Resource requests and limits for memcached-parquet-page. When empty and `deriveResources` is true, derived as in the loki chart: memory request and limit of round(1.2 * allocatedMemory)Mi and a CPU request of `allocatedCPU` |
| memcachedParquetPage.service.annotations | object | `{}` | Annotations for memcached-parquet-page service |
| memcachedParquetPage.timeout | string | `"500ms"` | Timeout for parquet-page cache operations |
| memcachedParquetPage.tolerations | list | `[]` | Tolerations for memcached-parquet-page pods |
| memcachedParquetPage.topologySpreadConstraints | string | Defaults to allow skew no more than 1 node per AZ | topologySpread for memcached-parquet-page pods. Passed through `tpl` and, thus, to be configured as string |
| metaMonitoring.grafanaAgent.annotations | object | `{}` | Annotations to add to all monitoring.grafana.com custom resources. Does not affect the ServiceMonitors for kubernetes metrics; use serviceMonitor.annotations for that. |
| metaMonitoring.grafanaAgent.enabled | bool | `false` | Controls whether to create PodLogs, MetricsInstance, LogsInstance, and GrafanaAgent CRs to scrape the ServiceMonitors of the chart and ship metrics and logs to the remote endpoints below. Note that you need to configure serviceMonitor in order to have some metrics available. |
| metaMonitoring.grafanaAgent.installOperator | bool | `false` | Controls whether to install the Grafana Agent Operator and its CRDs. Note that helm will not install CRDs if this flag is enabled during an upgrade. In that case install the CRDs manually from https://github.com/grafana/agent/tree/main/production/operator/crds |
| metaMonitoring.grafanaAgent.labels | object | `{}` | Labels to add to all monitoring.grafana.com custom resources. Does not affect the ServiceMonitors for kubernetes metrics; use serviceMonitor.labels for that. |
| metaMonitoring.grafanaAgent.logs.additionalClientConfigs | list | `[]` | Client configurations for the LogsInstance that will scrape Mimir pods. Follows the format of .remote. |
| metaMonitoring.grafanaAgent.logs.remote | object | `{"auth":{"passwordSecretKey":"","passwordSecretName":"","tenantId":"","username":""},"url":""}` | Default destination for logs. The config here is translated to Promtail client configuration to write logs to this Loki-compatible remote. Optional. |
| metaMonitoring.grafanaAgent.logs.remote.auth.passwordSecretKey | string | `""` | The value under this key in passwordSecretName will be used as the basic authentication password. Required only if passwordSecretName is set. |
| metaMonitoring.grafanaAgent.logs.remote.auth.passwordSecretName | string | `""` | The value under key passwordSecretKey in this secret will be used as the basic authentication password. Required only if passwordSecretKey is set. |
| metaMonitoring.grafanaAgent.logs.remote.auth.tenantId | string | `""` | Used to set X-Scope-OrgID header on requests. Usually not used in combination with username and password. |
| metaMonitoring.grafanaAgent.logs.remote.auth.username | string | `""` | Basic authentication username. Optional. |
| metaMonitoring.grafanaAgent.logs.remote.url | string | `""` | Full URL for Loki push endpoint. Usually ends in /loki/api/v1/push |
| metaMonitoring.grafanaAgent.metrics.additionalRemoteWriteConfigs | list | `[]` | Additional remote-write for the MetricsInstance that will scrape Mimir pods. Follows the format of .remote. |
| metaMonitoring.grafanaAgent.metrics.remote | object | `{"auth":{"passwordSecretKey":"","passwordSecretName":"","username":""},"headers":{},"url":""}` | Default destination for metrics. The config here is translated to remote_write configuration to push metrics to this Prometheus-compatible remote. Optional. Note that you need to configure serviceMonitor in order to have some metrics available. |
| metaMonitoring.grafanaAgent.metrics.remote.auth.passwordSecretKey | string | `""` | The value under this key in passwordSecretName will be used as the basic authentication password. Required only if passwordSecretName is set. |
| metaMonitoring.grafanaAgent.metrics.remote.auth.passwordSecretName | string | `""` | The value under key passwordSecretKey in this secret will be used as the basic authentication password. Required only if passwordSecretKey is set. |
| metaMonitoring.grafanaAgent.metrics.remote.auth.username | string | `""` | Basic authentication username. Optional. |
| metaMonitoring.grafanaAgent.metrics.remote.headers | object | `{}` | Used to add HTTP headers to remote-write requests. |
| metaMonitoring.grafanaAgent.metrics.remote.url | string | `""` | Full URL for Prometheus remote-write. Usually ends in /push |
| metaMonitoring.grafanaAgent.metrics.scrapeK8s.enabled | bool | `true` | When grafanaAgent.enabled and serviceMonitor.enabled, controls whether to create ServiceMonitors CRs for cadvisor, kubelet, and kube-state-metrics. The scraped metrics are reduced to those pertaining to Mimir pods only. |
| metaMonitoring.grafanaAgent.metrics.scrapeK8s.kubeStateMetrics | object | `{"labelSelectors":{"app.kubernetes.io/name":"kube-state-metrics"},"namespace":"kube-system"}` | Controls service discovery of kube-state-metrics. |
| metaMonitoring.grafanaAgent.namespace | string | `""` | Sets the namespace of the resources. Leave empty or unset to use the same namespace as the Helm release. |
| metaMonitoring.serviceMonitor.annotations | object | `{}` | ServiceMonitor annotations |
| metaMonitoring.serviceMonitor.enabled | bool | `false` | If enabled, ServiceMonitor resources for Prometheus Operator are created |
| metaMonitoring.serviceMonitor.interval | string | `nil` | ServiceMonitor scrape interval |
| metaMonitoring.serviceMonitor.labels | object | `{}` | Additional ServiceMonitor labels |
| metaMonitoring.serviceMonitor.metricRelabelings | list | `[]` | ServiceMonitor metric relabel configs to apply to samples before ingestion https://github.com/prometheus-operator/prometheus-operator/blob/main/Documentation/api.md#endpoint |
| metaMonitoring.serviceMonitor.namespace | string | `nil` | Alternative namespace for ServiceMonitor resources |
| metaMonitoring.serviceMonitor.namespaceSelector | object | `{}` | Namespace selector for ServiceMonitor resources |
| metaMonitoring.serviceMonitor.relabelings | list | `[]` | ServiceMonitor relabel configs to apply to samples before scraping https://github.com/prometheus-operator/prometheus-operator/blob/master/Documentation/api.md#relabelconfig |
| metaMonitoring.serviceMonitor.scheme | string | `"http"` | ServiceMonitor will use http by default, but you can pick https as well |
| metaMonitoring.serviceMonitor.scrapeTimeout | string | `nil` | ServiceMonitor scrape timeout in Go duration format (e.g. 15s) |
| metaMonitoring.serviceMonitor.tlsConfig | string | `nil` | ServiceMonitor will use these tlsConfig settings to make the health check requests |
| metricsGenerator.affinity | string | Hard node and soft zone anti-affinity | Affinity for metrics-generator pods. Passed through `tpl` and, thus, to be configured as string |
| metricsGenerator.annotations | object | `{}` | Annotations for the metrics-generator StatefulSet |
| metricsGenerator.appProtocol | object | `{"grpc":null}` | Adds the appProtocol field to the metricsGenerator service. This allows metricsGenerator to work with istio protocol selection. |
| metricsGenerator.appProtocol.grpc | string | `nil` | Set the optional gRPC service protocol. Ex: "grpc", "http2" or "https" |
| metricsGenerator.autoscaling.enabled | bool | `false` | Enable autoscaling for the metrics-generator. Requires `hpa.enabled` or `keda.enabled`. |
| metricsGenerator.autoscaling.hpa | object | `{"behavior":{},"enabled":false,"targetCPUUtilizationPercentage":100,"targetMemoryUtilizationPercentage":null}` | Autoscaling via HPA object |
| metricsGenerator.autoscaling.hpa.behavior | object | `{}` | Autoscaling behavior configuration for the metrics-generator |
| metricsGenerator.autoscaling.hpa.targetCPUUtilizationPercentage | int | `100` | Target CPU utilisation percentage for the metrics-generator |
| metricsGenerator.autoscaling.hpa.targetMemoryUtilizationPercentage | string | `nil` | Target memory utilisation percentage for the metrics-generator |
| metricsGenerator.autoscaling.keda | object | `{"advanced":{},"annotations":{},"cooldownPeriod":null,"enabled":false,"fallback":{},"initialCooldownPeriod":null,"pollingInterval":null,"triggers":[]}` | Autoscaling via keda/ScaledObject |
| metricsGenerator.autoscaling.keda.triggers | list | `[]` | List of autoscaling triggers for the metrics-generator. At least one is required. |
| metricsGenerator.autoscaling.maxReplicas | int | `3` | Maximum autoscaling replicas for the metrics-generator |
| metricsGenerator.autoscaling.minReplicas | int | `1` | Minimum autoscaling replicas for the metrics-generator |
| metricsGenerator.config | object | `{"metrics_ingestion_time_range_slack":"30s","processor":{"service_graphs":{"dimensions":[],"histogram_buckets":[0.1,0.2,0.4,0.8,1.6,3.2,6.4,12.8],"max_items":10000,"wait":"10s","workers":10},"span_metrics":{"dimensions":[],"histogram_buckets":[0.002,0.004,0.008,0.016,0.032,0.064,0.128,0.256,0.512,1.02,2.05,4.1]}},"registry":{"collection_interval":"15s","external_labels":{},"stale_duration":"15m"},"storage":{"path":"/var/tempo/wal","remote_write":[],"remote_write_add_org_id_header":true,"remote_write_flush_deadline":"1m","wal":null}}` | More information on configuration: https://grafana.com/docs/tempo/latest/configuration/#metrics-generator |
| metricsGenerator.config.metrics_ingestion_time_range_slack | string | `"30s"` | Used by the local blocks processor to store a wal for traces. |
| metricsGenerator.config.processor.service_graphs | object | `{"dimensions":[],"histogram_buckets":[0.1,0.2,0.4,0.8,1.6,3.2,6.4,12.8],"max_items":10000,"wait":"10s","workers":10}` | For processors to be enabled and generate metrics, pass the names of the processors to `overrides.defaults.metrics_generator.processors` value like `[service-graphs, span-metrics]`. |
| metricsGenerator.config.processor.service_graphs.dimensions | list | `[]` | The resource and span attributes to be added to the service graph metrics, if present. |
| metricsGenerator.config.processor.span_metrics.dimensions | list | `[]` | The resource and span attributes to be added to the span metrics, if present. |
| metricsGenerator.config.storage.remote_write | list | `[]` | https://prometheus.io/docs/prometheus/latest/configuration/configuration/#remote_write |
| metricsGenerator.dnsConfig | object | `{}` | Pod DNS config for this component. Falls back to `defaults.dnsConfig`, then `tempo.dnsConfig`. |
| metricsGenerator.enabled | bool | `false` | Specifies whether a metrics-generator should be deployed |
| metricsGenerator.extraArgs | list | `[]` | Additional CLI args for the metrics-generator |
| metricsGenerator.extraContainers | list | `[]` | Containers to add to the metrics-generator pods |
| metricsGenerator.extraEnv | list | `[]` | Environment variables to add to the metrics-generator pods |
| metricsGenerator.extraEnvFrom | list | `[]` | Environment variables from secrets or configmaps to add to the metrics-generator pods |
| metricsGenerator.extraVolumeMounts | list | `[]` | Extra volumes for metrics-generator pods |
| metricsGenerator.extraVolumes | list | `[]` | Extra volumes for metrics-generator deployment |
| metricsGenerator.hostAliases | list | `[]` | hostAliases to add |
| metricsGenerator.image.pullSecrets | list | `[]` | Optional list of imagePullSecrets. Overrides `tempo.image.pullSecrets` |
| metricsGenerator.image.registry | string | `nil` | The Docker registry for the metrics-generator image. Overrides `tempo.image.registry` |
| metricsGenerator.image.repository | string | `nil` | Docker image repository for the metrics-generator image. Overrides `tempo.image.repository` |
| metricsGenerator.image.tag | string | `nil` | Docker image tag for the metrics-generator image. Overrides `tempo.image.tag` |
| metricsGenerator.initContainers | list | `[]` | Init containers for the metrics generator pod |
| metricsGenerator.kind | string | `"Deployment"` | Kind of deployment [StatefulSet/Deployment] |
| metricsGenerator.maxUnavailable | int | `1` | Pod Disruption Budget maxUnavailable |
| metricsGenerator.minReadySeconds | int | `10` | Minimum number of seconds for which a newly created Pod should be ready without any of its containers crashing/terminating |
| metricsGenerator.nodeSelector | object | `{}` | Node selector for metrics-generator pods |
| metricsGenerator.persistence | object | `{"annotations":{},"enableStatefulSetRecreationForSizeChange":false,"enabled":false,"labels":{},"size":"10Gi","storageClass":null}` | Persistence configuration for metrics-generator |
| metricsGenerator.persistence.annotations | object | `{}` | Annotations for metrics generator PVCs |
| metricsGenerator.persistence.enableStatefulSetRecreationForSizeChange | bool | `false` | Enable StatefulSetRecreation for changes to PVC size. This means that the StatefulSet will be deleted, recreated (with the same name) and rolled when a change to the PVC size is detected. That way the PVC can be resized without manual intervention. |
| metricsGenerator.persistence.enabled | bool | `false` | Enable creating PVCs if you have kind set to StatefulSet. This disables using local disk or memory configured in walEmptyDir |
| metricsGenerator.persistence.labels | object | `{}` | Labels for metrics generator PVCs |
| metricsGenerator.persistence.storageClass | string | `nil` | Storage class to be used. If defined, storageClassName: <storageClass>. If set to "-", storageClassName: "", which disables dynamic provisioning. If empty or set to null, no storageClassName spec is set, choosing the default provisioner (gp2 on AWS, standard on GKE, AWS, and OpenStack). |
| metricsGenerator.persistentVolumeClaimRetentionPolicy.enabled | bool | `false` | Enable Persistent volume retention policy for StatefulSet |
| metricsGenerator.persistentVolumeClaimRetentionPolicy.whenDeleted | string | `"Retain"` | Volume retention behavior that applies when the StatefulSet is deleted |
| metricsGenerator.persistentVolumeClaimRetentionPolicy.whenScaled | string | `"Retain"` | Volume retention behavior when the replica count of the StatefulSet is reduced |
| metricsGenerator.podAnnotations | object | `{}` | Annotations for metrics-generator pods |
| metricsGenerator.podDisruptionBudget | object | `{"enabled":true,"unhealthyPodEvictionPolicy":""}` | Pod Disruption Budget configuration |
| metricsGenerator.podDisruptionBudget.enabled | bool | `true` | Enable PodDisruptionBudget for metrics-generator |
| metricsGenerator.podDisruptionBudget.unhealthyPodEvictionPolicy | string | `""` | Set unhealthyPodEvictionPolicy for the metrics-generator PodDisruptionBudget. Requires policy/v1. |
| metricsGenerator.podLabels | object | `{}` | Labels for metrics-generator pods |
| metricsGenerator.ports | list | `[{"name":"grpc","port":9095,"service":true},{"name":"http-memberlist","port":7946,"service":false},{"name":"http-metrics","port":3200,"service":true}]` | Default ports |
| metricsGenerator.priorityClassName | string | `nil` | The name of the PriorityClass for metrics-generator pods |
| metricsGenerator.replicas | int | `1` | Number of replicas for the metrics-generator. Ignored when `autoscaling.enabled` is true. |
| metricsGenerator.resources | object | `{}` | Resource requests and limits for the metrics-generator |
| metricsGenerator.service.annotations | object | `{}` | Annotations for Metrics Generator service |
| metricsGenerator.service.trafficDistribution | string | `nil` | Traffic distribution for the Metrics Generator service (PreferSameZone or PreferSameNode). Overrides tempo.service.trafficDistribution. |
| metricsGenerator.serviceDiscovery.annotations | object | `{}` | Annotations for Metrics Generator discovery service |
| metricsGenerator.startupProbe | object | `{}` | Startup probe for metrics-generator pods. Deep-merged over `tempo.startupProbe`. |
| metricsGenerator.terminationGracePeriodSeconds | int | `300` | Grace period to allow the metrics-generator to shutdown before it is killed. Especially for the ingestor, this must be increased. It must be long enough so metrics-generators can be gracefully shutdown flushing/transferring all data and to successfully leave the member ring on shutdown. |
| metricsGenerator.tolerations | list | `[]` | Tolerations for metrics-generator pods |
| metricsGenerator.topologySpreadConstraints | string | Defaults to allow skew no more then 1 node per AZ | topologySpread for metrics-generator pods. Passed through `tpl` and, thus, to be configured as string |
| metricsGenerator.walEmptyDir | object | `{}` | The EmptyDir location where the /var/tempo will be mounted on. Defaults to local disk, can be set to memory. |
| multitenancyEnabled | bool | `false` |  |
| overrides | object | `{"defaults":{},"per_tenant_override_config":"/runtime-config/overrides.yaml"}` | The standard overrides configuration section. This can include a `defaults` object for applying to all tenants (not to be confused with the `global` property of the same name, which overrides `max_byte_per_trace` for all tenants). For an example on how to enable the metrics generator using the `overrides` object, see the 'Activate metrics generator' section below. Refer to [Standard overrides](https://grafana.com/docs/tempo/latest/configuration/#standard-overrides) for more details. |
| overrides.defaults | object | `{}` | default config values for all tenants, can be overridden by per-tenant overrides. If a tenant's specific overrides are not found in the `per_tenant_overrides` block, the values in this `default` block will be used. Configs inside this block should follow the new overrides indentation format |
| overrides.per_tenant_override_config | string | `"/runtime-config/overrides.yaml"` | Path to the per tenant override config file. The values of the `per_tenant_overrides` config below will be written to the default path which is `/runtime-config/overrides.yaml`. Users can set tenant-specific overrides settings in a separate file and point per_tenant_override_config to it if not using the per_tenant_overrides block below. |
| per_tenant_overrides | string | `nil` | The `per tenant` runtime overrides in place of the `per_tenant_override_config` file for Tempo (see `overrides` and the `per_tenant_override_config` property). This allows overriding the configs like `ingestion` and `global` values on a per-tenant basis. Note that *all* values must be given for each per-tenant configuration block. Refer to [Runtime overrides](https://grafana.com/docs/tempo/latest/configuration/#runtime-overrides) documentation for more details. |
| prometheusRule.annotations | object | `{}` | PrometheusRule annotations |
| prometheusRule.enabled | bool | `false` | If enabled, a PrometheusRule resource for Prometheus Operator is created |
| prometheusRule.groups | list | `[]` | Contents of Prometheus rules file |
| prometheusRule.labels | object | `{}` | Additional PrometheusRule labels |
| prometheusRule.namespace | string | `nil` | Alternative namespace for the PrometheusRule resource |
| provisioner.additionalTenants | list | `[]` | Additional tenants to be created. Each tenant will get a read and write policy and associated token. Tenant must have a name and a namespace for the secret containing the token to be created in. For example additionalTenants:   - name: tempo     secretNamespace: grafana |
| provisioner.affinity | object | `{}` | Affinity for tokengen Pods |
| provisioner.annotations | object | `{}` | Additional annotations for the `provisioner` Job |
| provisioner.apiUrl | string | `""` | URL for the admin API service. Must be set to a valid URL. Example: "http://tempo-admin-api.namespace.svc:3100" |
| provisioner.enabled | bool | `false` | Whether the job should be part of the deployment |
| provisioner.env | list | `[]` | Additional Kubernetes environment |
| provisioner.extraArgs | object | `{}` | Additional arguments for the provisioner command |
| provisioner.extraVolumeMounts | list | `[]` | Volume mounts to add to the provisioner pods |
| provisioner.extraVolumes | list | `[]` | Volumes to add to the provisioner pods |
| provisioner.hookType | string | `"post-install"` | Hook type(s) to customize when the job runs.  defaults to post-install |
| provisioner.image | object | `{"digest":null,"pullPolicy":"IfNotPresent","registry":"us-docker.pkg.dev","repository":"grafanalabs-global/docker-enterprise-provisioner-prod/enterprise-provisioner","tag":null}` | Provisioner image to Utilize |
| provisioner.image.digest | string | `nil` | Overrides the image tag with an image digest |
| provisioner.image.pullPolicy | string | `"IfNotPresent"` | Docker image pull policy |
| provisioner.image.registry | string | `"us-docker.pkg.dev"` | The Docker registry |
| provisioner.image.repository | string | `"grafanalabs-global/docker-enterprise-provisioner-prod/enterprise-provisioner"` | Docker image repository |
| provisioner.image.tag | string | `nil` | Overrides the image tag whose default is the chart's appVersion |
| provisioner.labels | object | `{}` | Additional labels for the `provisioner` Job |
| provisioner.nodeSelector | object | `{}` | Node selector for tokengen Pods |
| provisioner.priorityClassName | string | `nil` | The name of the PriorityClass for provisioner Job |
| provisioner.provisionedSecretPrefix | string | `nil` | Name of the secret to store provisioned tokens in |
| provisioner.securityContext | object | `{"runAsGroup":10001,"runAsNonRoot":true,"runAsUser":10001}` | Run containers as nonroot user (uid=10001)` |
| provisioner.tolerations | list | `[]` | Tolerations for tokengen Pods |
| querier.affinity | string | Soft node and soft zone anti-affinity | Affinity for querier pods. Passed through `tpl` and, thus, to be configured as string |
| querier.annotations | object | `{}` | Annotations for querier deployment |
| querier.appProtocol | object | `{"grpc":null}` | Adds the appProtocol field to the querier service. This allows querier to work with istio protocol selection. |
| querier.appProtocol.grpc | string | `nil` | Set the optional gRPC service protocol. Ex: "grpc", "http2" or "https" |
| querier.autoscaling.behavior | object | `{}` | Autoscaling behavior configuration for the querier |
| querier.autoscaling.enabled | bool | `false` | Enable autoscaling for the querier |
| querier.autoscaling.maxReplicas | int | `3` | Maximum autoscaling replicas for the querier |
| querier.autoscaling.minReplicas | int | `1` | Minimum autoscaling replicas for the querier |
| querier.autoscaling.targetCPUUtilizationPercentage | int | `60` | Target CPU utilisation percentage for the querier |
| querier.autoscaling.targetMemoryUtilizationPercentage | string | `nil` | Target memory utilisation percentage for the querier |
| querier.config.frontend_worker.grpc_client_config | object | `{}` | gRPC client configuration |
| querier.config.max_concurrent_queries | int | `20` | This value controls the overall number of simultaneous subqueries that the querier will service at once. It does not distinguish between the types of queries. |
| querier.config.search.query_timeout | string | `"30s"` | Timeout for search requests |
| querier.config.trace_by_id.query_timeout | string | `"10s"` | Timeout for trace lookup requests |
| querier.dnsConfig | object | `{}` | Pod DNS config for this component. Falls back to `defaults.dnsConfig`, then `tempo.dnsConfig`. |
| querier.extraArgs | list | `[]` | Additional CLI args for the querier |
| querier.extraContainers | list | `[]` | Containers to add to the querier pods |
| querier.extraEnv | list | `[]` | Environment variables to add to the querier pods |
| querier.extraEnvFrom | list | `[]` | Environment variables from secrets or configmaps to add to the querier pods |
| querier.extraPorts | list | `[]` | Additional ports to expose on the querier container. Standard ports (http-metrics, http-memberlist) are always added automatically. |
| querier.extraVolumeMounts | list | `[]` | Extra volumes for querier pods |
| querier.extraVolumes | list | `[]` | Extra volumes for querier deployment |
| querier.hostAliases | list | `[]` | hostAliases to add |
| querier.image.pullSecrets | list | `[]` | Optional list of imagePullSecrets. Overrides `tempo.image.pullSecrets` |
| querier.image.registry | string | `nil` | The Docker registry for the querier image. Overrides `tempo.image.registry` |
| querier.image.repository | string | `nil` | Docker image repository for the querier image. Overrides `tempo.image.repository` |
| querier.image.tag | string | `nil` | Docker image tag for the querier image. Overrides `tempo.image.tag` |
| querier.initContainers | list | `[]` | Init containers for the querier pod |
| querier.livenessProbe | object | `{}` | Liveness probe for querier pods. Deep-merged over `tempo.livenessProbe`. |
| querier.maxSurge | int | `0` | Max Surge for querier pods |
| querier.maxUnavailable | int | `1` | Pod Disruption Budget maxUnavailable |
| querier.minReadySeconds | int | `10` | Minimum number of seconds for which a newly created Pod should be ready without any of its containers crashing/terminating |
| querier.nodeSelector | object | `{}` | Node selector for querier pods |
| querier.podAnnotations | object | `{}` | Annotations for querier pods |
| querier.podDisruptionBudget | object | `{"enabled":true,"unhealthyPodEvictionPolicy":""}` | Pod Disruption Budget configuration |
| querier.podDisruptionBudget.enabled | bool | `true` | Enable PodDisruptionBudget for querier |
| querier.podDisruptionBudget.unhealthyPodEvictionPolicy | string | `""` | Set unhealthyPodEvictionPolicy for the querier PodDisruptionBudget. Requires policy/v1. |
| querier.podLabels | object | `{}` | Labels for querier pods |
| querier.priorityClassName | string | `nil` | The name of the PriorityClass for querier pods |
| querier.readinessProbe | object | `{}` | Readiness probe for querier pods. Deep-merged over `tempo.readinessProbe`. |
| querier.replicas | int | `1` | Number of replicas for the querier |
| querier.resources | object | `{}` | Resource requests and limits for the querier |
| querier.rollingUpdate.maxUnavailable | int | `1` | Maximum number of Pods that can be unavailable during the update process |
| querier.service.annotations | object | `{}` | Annotations for querier service |
| querier.service.trafficDistribution | string | `nil` | Traffic distribution for the querier service (PreferSameZone or PreferSameNode). Overrides tempo.service.trafficDistribution. |
| querier.startupProbe | object | `{}` | Startup probe for querier pods. Deep-merged over `tempo.startupProbe`. |
| querier.terminationGracePeriodSeconds | int | `30` | Grace period to allow the querier to shutdown before it is killed |
| querier.tolerations | list | `[]` | Tolerations for querier pods |
| querier.topologySpreadConstraints | string | Defaults to allow skew no more then 1 node per AZ | topologySpread for querier pods. Passed through `tpl` and, thus, to be configured as string |
| queryFrontend.affinity | string | Soft node and soft zone anti-affinity | Affinity for query-frontend pods. Passed through `tpl` and, thus, to be configured as string |
| queryFrontend.annotations | object | `{}` | Annotations for the query-frontend Deployment |
| queryFrontend.appProtocol | object | `{"grpc":null,"http":null}` | Adds the appProtocol field to the queryFrontend service. This allows queryFrontend to work with istio protocol selection. |
| queryFrontend.appProtocol.grpc | string | `nil` | Set the optional gRPC service protocol. Ex: "grpc", "http2" or "https" |
| queryFrontend.appProtocol.http | string | `nil` | Set the optional HTTP service protocol. Ex: "http2" to let Grafana stream over the HTTP port through a service mesh. Requires streamOverHTTPEnabled: true, Tempo only serves HTTP/2 (h2c) on this port then |
| queryFrontend.autoscaling.behavior | object | `{}` | Autoscaling behavior configuration for the query-frontend |
| queryFrontend.autoscaling.enabled | bool | `false` | Enable autoscaling for the query-frontend |
| queryFrontend.autoscaling.maxReplicas | int | `3` | Maximum autoscaling replicas for the query-frontend |
| queryFrontend.autoscaling.minReplicas | int | `1` | Minimum autoscaling replicas for the query-frontend |
| queryFrontend.autoscaling.targetCPUUtilizationPercentage | int | `60` | Target CPU utilisation percentage for the query-frontend |
| queryFrontend.autoscaling.targetMemoryUtilizationPercentage | string | `nil` | Target memory utilisation percentage for the query-frontend |
| queryFrontend.config.max_outstanding_per_tenant | int | `2000` | Maximum number of outstanding requests per tenant per frontend; requests beyond this error with HTTP 429. |
| queryFrontend.config.max_retries | int | `2` | Number of times to retry a request sent to a querier |
| queryFrontend.config.metrics.concurrent_jobs | int | `1000` | The number of concurrent jobs to execute when querying the backend. |
| queryFrontend.config.metrics.duration_slo | string | `"0s"` | If set to a non-zero value, it's value will be used to decide if query is within SLO or not. Query is within SLO if it returned 200 within duration_slo seconds OR processed throughput_slo bytes/s data. NOTE: `duration_slo` and `throughput_bytes_slo` both must be configured for it to work |
| queryFrontend.config.metrics.interval | string | `"5m"` | The target length of time for each job to handle when querying the backend. |
| queryFrontend.config.metrics.max_duration | string | `"3h"` | The maximum allowed time range for a metrics query. 0 disables this limit. |
| queryFrontend.config.metrics.query_backend_after | string | `"15m"` | query_backend_after controls where the query-frontend searches for traces. Time ranges newer than query_backend_after will be searched in the live-stores only. Time ranges older than query_backend_after will be searched in the backend/object storage only. |
| queryFrontend.config.metrics.target_bytes_per_job | int | `104857600` | The target number of bytes for each job to handle when querying the backend. |
| queryFrontend.config.metrics.throughput_bytes_slo | int | `0` | If set to a non-zero value, it's value will be used to decide if query is within SLO or not. Query is within SLO if it returned 200 within duration_slo seconds OR processed throughput_slo bytes/s data. |
| queryFrontend.config.search.concurrent_jobs | int | `1000` | The number of concurrent jobs to execute when searching the backend |
| queryFrontend.config.search.max_spans_per_span_set | int | `100` | The maximum allowed value of spans per span set. 0 disables this limit. |
| queryFrontend.config.search.target_bytes_per_job | int | `104857600` | The target number of bytes for each job to handle when performing a backend search |
| queryFrontend.config.trace_by_id | object | `{"blocks_per_shard":null,"query_shards":50}` | Trace by ID lookup configuration |
| queryFrontend.config.trace_by_id.blocks_per_shard | string | `nil` | Number of blocks per shard of a trace by ID query (Tempo 3.1+). The number of shards follows the number of blocks in the queried time range, capped by `max_outstanding_per_tenant`. Unset uses Tempo's default of 30. Set to 0 to use the fixed `query_shards` instead. |
| queryFrontend.config.trace_by_id.query_shards | int | `50` | Fixed number of shards to split a trace by ID query into. Since Tempo 3.1 it only applies when `blocks_per_shard` is 0. |
| queryFrontend.dnsConfig | object | `{}` | Pod DNS config for this component. Falls back to `defaults.dnsConfig`, then `tempo.dnsConfig`. |
| queryFrontend.extraArgs | list | `[]` | Additional CLI args for the query-frontend |
| queryFrontend.extraContainers | list | `[]` | Containers to add to the query-frontend pods |
| queryFrontend.extraEnv | list | `[]` | Environment variables to add to the query-frontend pods |
| queryFrontend.extraEnvFrom | list | `[]` | Environment variables from secrets or configmaps to add to the query-frontend pods |
| queryFrontend.extraPorts | list | `[{"containerPort":9095,"name":"grpc","protocol":"TCP"}]` | Additional ports to expose on the query-frontend container. The gRPC port is included by default. Standard ports (http-metrics, http-memberlist) are always added automatically by the pod template. |
| queryFrontend.extraVolumeMounts | list | `[]` | Extra volumes for query-frontend pods |
| queryFrontend.extraVolumes | list | `[]` | Extra volumes for query-frontend deployment |
| queryFrontend.hostAliases | list | `[]` | hostAliases to add |
| queryFrontend.image.pullSecrets | list | `[]` | Optional list of imagePullSecrets. Overrides `tempo.image.pullSecrets` |
| queryFrontend.image.registry | string | `nil` | The Docker registry for the query-frontend image. Overrides `tempo.image.registry` |
| queryFrontend.image.repository | string | `nil` | Docker image repository for the query-frontend image. Overrides `tempo.image.repository` |
| queryFrontend.image.tag | string | `nil` | Docker image tag for the query-frontend image. Overrides `tempo.image.tag` |
| queryFrontend.ingress.annotations | object | `{}` | Annotations for the Jaeger ingress |
| queryFrontend.ingress.enabled | bool | `false` | Specifies whether an ingress for the Jaeger should be created |
| queryFrontend.ingress.hosts | list | `[{"host":"query.tempo.example.com","paths":[{"path":"/"}]}]` | Hosts configuration for the Jaeger ingress |
| queryFrontend.ingress.tls | list | `[{"hosts":["query.tempo.example.com"],"secretName":"tempo-query-tls"}]` | TLS configuration for the Jaeger ingress |
| queryFrontend.initContainers | list | `[]` | Init containers for the query-frontend pod |
| queryFrontend.livenessProbe | object | `{}` | Liveness probe for query-frontend pods. Deep-merged over `tempo.livenessProbe`. |
| queryFrontend.maxUnavailable | int | `1` | Pod Disruption Budget maxUnavailable |
| queryFrontend.mcp_server.enabled | bool | `false` | Enables Tempo MCP Server |
| queryFrontend.minReadySeconds | int | `10` | Minimum number of seconds for which a newly created Pod should be ready without any of its containers crashing/terminating |
| queryFrontend.nodeSelector | object | `{}` | Node selector for query-frontend pods |
| queryFrontend.podAnnotations | object | `{}` | Annotations for query-frontend pods |
| queryFrontend.podDisruptionBudget | object | `{"enabled":true,"unhealthyPodEvictionPolicy":""}` | Pod Disruption Budget configuration |
| queryFrontend.podDisruptionBudget.enabled | bool | `true` | Enable PodDisruptionBudget for query-frontend |
| queryFrontend.podDisruptionBudget.unhealthyPodEvictionPolicy | string | `""` | Set unhealthyPodEvictionPolicy for the query-frontend PodDisruptionBudget. Requires policy/v1. |
| queryFrontend.podLabels | object | `{}` | Labels for queryFrontend pods |
| queryFrontend.priorityClassName | string | `nil` | The name of the PriorityClass for query-frontend pods |
| queryFrontend.query.config | string | `"backend: 127.0.0.1:3200\n"` |  |
| queryFrontend.query.enabled | bool | `false` | Required for grafana version <7.5 for compatibility with jaeger-ui. Doesn't work on ARM arch |
| queryFrontend.query.extraArgs | list | `[]` | Additional CLI args for tempo-query pods |
| queryFrontend.query.extraEnv | list | `[]` | Environment variables to add to the tempo-query pods |
| queryFrontend.query.extraEnvFrom | list | `[]` | Environment variables from secrets or configmaps to add to the tempo-query pods |
| queryFrontend.query.extraVolumeMounts | list | `[]` | Extra volumes for tempo-query pods |
| queryFrontend.query.extraVolumes | list | `[]` | Extra volumes for tempo-query deployment |
| queryFrontend.query.image.pullSecrets | list | `[]` | Optional list of imagePullSecrets. Overrides `tempo.image.pullSecrets` |
| queryFrontend.query.image.registry | string | `nil` | The Docker registry for the tempo-query image. Overrides `tempo.image.registry` |
| queryFrontend.query.image.repository | string | `"grafana/tempo-query"` | Docker image repository for the tempo-query image. Overrides `tempo.image.repository` |
| queryFrontend.query.image.tag | string | `nil` | Docker image tag for the tempo-query image. Overrides `tempo.image.tag` |
| queryFrontend.query.resources | object | `{}` | Resource requests and limits for the query |
| queryFrontend.readinessProbe | object | `{}` | Readiness probe for query-frontend pods. Deep-merged over `tempo.readinessProbe`. |
| queryFrontend.replicas | int | `1` | Number of replicas for the query-frontend |
| queryFrontend.resources | object | `{}` | Resource requests and limits for the query-frontend |
| queryFrontend.route | object | `{"main":{"additionalRules":[],"annotations":{},"apiVersion":"","enabled":false,"filters":[],"hostnames":[],"kind":"HTTPRoute","labels":{},"matches":[{"path":{"type":"PathPrefix","value":"/"}}],"parentRefs":[],"timeouts":{}}}` | Gateway API route configuration for the query-frontend (Jaeger UI). Multiple routes can be added by adding a dictionary key like the 'main' route. |
| queryFrontend.route.main.additionalRules | list | `[]` | Additional custom rules that can be added to the route |
| queryFrontend.route.main.annotations | object | `{}` | Route annotations |
| queryFrontend.route.main.apiVersion | string | `""` | Set the route apiVersion, e.g. gateway.networking.k8s.io/v1 or gateway.networking.k8s.io/v1beta1 If not set, the latest available version will be auto-detected |
| queryFrontend.route.main.enabled | bool | `false` | Specifies whether a Gateway API route for the query-frontend should be created |
| queryFrontend.route.main.filters | list | `[]` | Filters define the filters that are applied to requests that match this rule. |
| queryFrontend.route.main.hostnames | list | `[]` | Hostnames for the route |
| queryFrontend.route.main.kind | string | `"HTTPRoute"` | Set the route kind Valid options are GRPCRoute, HTTPRoute, TCPRoute, TLSRoute, UDPRoute |
| queryFrontend.route.main.labels | object | `{}` | Route labels |
| queryFrontend.route.main.matches | list | `[{"path":{"type":"PathPrefix","value":"/"}}]` | Matches define conditions for matching incoming requests |
| queryFrontend.route.main.parentRefs | list | `[]` | Parent references (gateway to attach to) |
| queryFrontend.route.main.timeouts | object | `{}` | Timeouts define the timeouts that can be configured for an HTTP request. Ref. https://gateway-api.sigs.k8s.io/api-types/httproute/#timeouts-optional |
| queryFrontend.service.annotations | object | `{}` | Annotations for queryFrontend service |
| queryFrontend.service.grpcPort | int | `9095` | gRPC Port of the query-frontend service |
| queryFrontend.service.httpMetricsPort | int | `3200` | http Metrics port of the query-frontend service |
| queryFrontend.service.labels | object | `{}` | Labels for queryFrontend service |
| queryFrontend.service.loadBalancerIP | string | `""` | If type is LoadBalancer you can assign the IP to the LoadBalancer |
| queryFrontend.service.loadBalancerSourceRanges | list | `[]` | If type is LoadBalancer limit incoming traffic from IPs. |
| queryFrontend.service.port | int | `16686` | Port of the query-frontend service |
| queryFrontend.service.trafficDistribution | string | `nil` | Traffic distribution for the queryFrontend service (PreferSameZone or PreferSameNode). Overrides tempo.service.trafficDistribution. |
| queryFrontend.service.type | string | `"ClusterIP"` | Type of service for the queryFrontend |
| queryFrontend.serviceDiscovery.annotations | object | `{}` | Annotations for queryFrontendDiscovery service |
| queryFrontend.serviceDiscovery.labels | object | `{}` | Labels for queryFrontendDiscovery service |
| queryFrontend.startupProbe | object | `{}` | Startup probe for query-frontend pods. Deep-merged over `tempo.startupProbe`. |
| queryFrontend.terminationGracePeriodSeconds | int | `30` | Grace period to allow the query-frontend to shutdown before it is killed |
| queryFrontend.tolerations | list | `[]` | Tolerations for query-frontend pods |
| queryFrontend.topologySpreadConstraints | string | Defaults to allow skew no more then 1 node per AZ | topologySpread for query-frontend pods. Passed through `tpl` and, thus, to be configured as string |
| rbac.create | bool | `false` | Specifies whether RBAC manifests should be created |
| reportingEnabled | bool | `true` | If true, Tempo will report anonymous usage data about the shape of a deployment to Grafana Labs |
| rollout_operator.enabled | bool | `false` | Enable rollout-operator. It must be enabled when using Zone Aware Replication. |
| rollout_operator.podSecurityContext.fsGroup | int | `10001` |  |
| rollout_operator.podSecurityContext.runAsGroup | int | `10001` |  |
| rollout_operator.podSecurityContext.runAsNonRoot | bool | `true` |  |
| rollout_operator.podSecurityContext.runAsUser | int | `10001` |  |
| rollout_operator.podSecurityContext.seccompProfile.type | string | `"RuntimeDefault"` |  |
| rollout_operator.securityContext.allowPrivilegeEscalation | bool | `false` |  |
| rollout_operator.securityContext.capabilities.drop[0] | string | `"ALL"` |  |
| rollout_operator.securityContext.readOnlyRootFilesystem | bool | `true` |  |
| route | object | `{"main":{"annotations":{},"apiVersion":"","enabled":false,"hostnames":[],"kind":"HTTPRoute","labels":{},"parentRefs":[],"paths":{"backend-scheduler":[{"path":"/status/backendscheduler","pathType":"PathPrefix"}],"distributor":[{"path":"/v1/traces","pathType":"PathPrefix","port":4318},{"path":"/distributor/ring","pathType":"PathPrefix"},{"path":"/live-store/ring","pathType":"PathPrefix"},{"path":"/partition-ring","pathType":"PathPrefix"},{"path":"/metrics-generator/ring","pathType":"PathPrefix"},{"path":"/memberlist","pathType":"PathPrefix"}],"query-frontend":[{"path":"/api","pathType":"PathPrefix"}]}}}` | Gateway API route configuration. Multiple routes can be added by adding a dictionary key like the 'main' route. This is useful for creating both HTTPRoute and GRPCRoute resources (e.g. for OTLP HTTP + gRPC). |
| route.main.annotations | object | `{}` | Route annotations |
| route.main.apiVersion | string | `""` | Set the route apiVersion, e.g. gateway.networking.k8s.io/v1 or gateway.networking.k8s.io/v1beta1 If not set, the latest available version will be auto-detected |
| route.main.enabled | bool | `false` | Specifies whether a Gateway API route should be created |
| route.main.hostnames | list | `[]` | Hostnames for the route |
| route.main.kind | string | `"HTTPRoute"` | Set the route kind Valid options are GRPCRoute, HTTPRoute, TCPRoute, TLSRoute, UDPRoute |
| route.main.labels | object | `{}` | Route labels |
| route.main.parentRefs | list | `[]` | Parent references (gateway to attach to) |
| route.main.paths | object | `{"backend-scheduler":[{"path":"/status/backendscheduler","pathType":"PathPrefix"}],"distributor":[{"path":"/v1/traces","pathType":"PathPrefix","port":4318},{"path":"/distributor/ring","pathType":"PathPrefix"},{"path":"/live-store/ring","pathType":"PathPrefix"},{"path":"/partition-ring","pathType":"PathPrefix"},{"path":"/metrics-generator/ring","pathType":"PathPrefix"},{"path":"/memberlist","pathType":"PathPrefix"}],"query-frontend":[{"path":"/api","pathType":"PathPrefix"}]}` | Paths to route to backend services. Each key is a service name suffix, and the value is a list of path matches. |
| route.main.paths.distributor[0].pathType | string | `"PathPrefix"` | pathType for the match (e.g. PathPrefix, Exact) |
| route.main.paths.distributor[0].port | int | `4318` | OTLP HTTP receiver port. This path is only rendered when traces.otlp.http.enabled is true. |
| server.grpc_server_max_recv_msg_size | int | `4194304` | Max gRPC message size that can be received |
| server.grpc_server_max_send_msg_size | int | `4194304` | Max gRPC message size that can be sent |
| server.httpListenPort | int | `3200` | HTTP server listen host |
| server.http_server_read_timeout | string | `"30s"` | Read timeout for HTTP server |
| server.http_server_write_timeout | string | `"30s"` | Write timeout for HTTP server |
| server.logFormat | string | `"logfmt"` | Log format. Can be set to logfmt (default) or json. |
| server.logLevel | string | `"info"` | Log level. Can be set to debug, info (default), warn, error |
| serviceAccount.annotations | object | `{}` | Annotations for the service account |
| serviceAccount.automountServiceAccountToken | bool | `false` |  |
| serviceAccount.create | bool | `true` | Specifies whether a ServiceAccount should be created |
| serviceAccount.imagePullSecrets | list | `[]` | Image pull secrets for the service account |
| serviceAccount.labels | object | `{}` | Labels for the service account |
| serviceAccount.name | string | `nil` | The name of the ServiceAccount to use. If not set and create is true, a name is generated using the fullname template |
| storage.admin.backend | string | `"filesystem"` | The supported storage backends are gcs, s3 and azure, as specified in https://grafana.com/docs/enterprise-traces/latest/configure/reference/#admin_client_config |
| storage.trace.backend | string | `"local"` | The supported storage backends are gcs, s3 and azure, as specified in https://grafana.com/docs/tempo/latest/configuration/#storage |
| storage.trace.block.dedicated_columns | list | `[]` | Lis with dedicated attribute columns (only for vParquet3 or later) |
| storage.trace.block.version | string | `nil` | The supported block versions are specified here https://grafana.com/docs/tempo/latest/configuration/parquet/ |
| storage.trace.blocklist_poll | string | `"5m"` | How often to repoll the backend for new blocks |
| storage.trace.blocklist_poll_concurrency | string | `nil` | Number of blocks to process in parallel during polling. |
| storage.trace.blocklist_poll_fallback | string | `nil` | fallback to scanning the entire bucket. Set to false to disable this behavior. |
| storage.trace.blocklist_poll_stale_tenant_index | string | `nil` | The oldest allowable tenant index. |
| storage.trace.blocklist_poll_tenant_index_builders | string | `nil` | Maximum number of compactors that should build the tenant index. All other components will download the index. |
| storage.trace.empty_tenant_deletion_age | string | `nil` | How fast the poller will delete a tenant if it is empty. Will need to be enabled in 'empty_tenant_deletion_enabled'. |
| storage.trace.empty_tenant_deletion_enabled | string | `nil` | Delete empty tenants. |
| storage.trace.pool.max_workers | int | `400` | Total number of workers pulling jobs from the queue |
| storage.trace.pool.queue_depth | int | `20000` | Length of job queue. imporatant for querier as it queues a job for every block it has to search |
| storage.trace.search.prefetch_trace_count | int | `1000` | Number of traces to prefetch while scanning blocks. Increasing this value can improve trace search performance at the cost of memory. |
| streamOverHTTPEnabled | bool | `false` | Enable streaming over HTTP for tempo and Tempo gateway(nginx) |
| tempo.dnsConfig | object | `{}` | Pod DNS config applied to all components. Override per component with `<component>.dnsConfig` or `defaults.dnsConfig`. |
| tempo.image.pullPolicy | string | `"IfNotPresent"` |  |
| tempo.image.pullSecrets | list | `[]` | Optional list of imagePullSecrets. Overrides `global.image.pullSecrets` |
| tempo.image.registry | string | `nil` | The Docker registry. Overrides `global.image.registry` |
| tempo.image.repository | string | `"grafana/tempo"` | Docker image repository |
| tempo.image.tag | string | `nil` | Overrides the image tag whose default is the chart's appVersion |
| tempo.livenessProbe | object | `{}` | Liveness probe for all Tempo binary pods. Deep-merged over `defaults.livenessProbe`. |
| tempo.memberlist | object | `{"appProtocol":null,"service":{"annotations":{}}}` | Memberlist service configuration. |
| tempo.memberlist.appProtocol | string | `nil` | Adds the appProtocol field to the memberlist service. This allows memberlist to work with istio protocol selection. Set the optional service protocol. Ex: "tcp", "http" or "https". |
| tempo.memberlist.service | object | `{"annotations":{}}` | Adds the service field to the memberlist service |
| tempo.memberlist.service.annotations | object | `{}` | Sets optional annotations to the service field of the memberlist service. |
| tempo.podAnnotations | object | `{}` | Common annotations for all pods |
| tempo.podLabels | object | `{}` | Global labels for all tempo pods |
| tempo.podSecurityContext | object | `{"fsGroup":1000,"runAsNonRoot":true,"seccompProfile":{"type":"RuntimeDefault"}}` | podSecurityContext holds pod-level security attributes and common container settings. Applies to every Tempo pod, the gateway and memcached. A component-level `podSecurityContext` replaces it as a whole. |
| tempo.readinessProbe | object | `{}` | Readiness probe for all Tempo binary pods. Deep-merged over `defaults.readinessProbe`. |
| tempo.revisionHistoryLimit | int | `10` | The number of old ReplicaSets to retain to allow rollback |
| tempo.securityContext | object | `{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]},"readOnlyRootFilesystem":true,"runAsGroup":1000,"runAsNonRoot":true,"runAsUser":1000,"seccompProfile":{"type":"RuntimeDefault"}}` | SecurityContext holds container-level security attributes and common container settings. Applies to every Tempo container, the gateway, memcached and the memcached exporter. A component-level `containerSecurityContext` replaces it as a whole. |
| tempo.service.ipFamilies | list | `["IPv4"]` | Configure the IP families for all tempo services See the Service spec for details: https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#servicespec-v1-core |
| tempo.service.ipFamilyPolicy | string | `"SingleStack"` | Configure the IP family policy for all tempo services.  SingleStack, PreferDualStack or RequireDualStack |
| tempo.service.trafficDistribution | string | `nil` | Default traffic distribution for all non-headless tempo services (PreferSameZone or PreferSameNode). See https://kubernetes.io/docs/concepts/services-networking/service/#traffic-distribution. Can be overridden per component via <component>.service.trafficDistribution. |
| tempo.startupProbe | object | `{}` | Startup probe for all Tempo binary pods. Deep-merged over `defaults.startupProbe`. |
| tempo.structuredConfig | object | `{}` | Structured tempo configuration |
| tempo.useHeadlessGoverningService | bool | `false` | Point the live-store, block-builder, backend-scheduler, backend-worker and metrics-generator StatefulSets at the headless Service of their own component as the governing service, and publish the not-ready addresses of those Services. The default `false` keeps the short, unprefixed name that the chart has always written. That name matches no Service, so the stable per-pod DNS names do not resolve. The memcached StatefulSets already write the full resource name and are not affected. `spec.serviceName` is immutable, and a pod takes its subdomain at creation only. Enable this only together with the manual StatefulSet delete and the pod restart described under `Upgrading` in the chart README. |
| tests.integration.enabled | bool | `false` | Enable helm test hooks that run a BATS trace roundtrip against the live cluster. WARNING: enabling this and running `helm test` ingests real trace data into object storage. Traces age out via retention; Tempo has no delete API. |
| tokengenJob.adminTokenSecret | string | `"admin-token"` | Name of the secret to store the admin token. If not specified, defaults to "<release-name>-admin-token" |
| tokengenJob.annotations | object | `{}` |  |
| tokengenJob.containerSecurityContext | object | `{"readOnlyRootFilesystem":true}` | The SecurityContext for tokenjobgen containers |
| tokengenJob.enable | bool | `true` |  |
| tokengenJob.env | list | `[]` |  |
| tokengenJob.extraArgs | object | `{}` |  |
| tokengenJob.extraEnvFrom | list | `[]` |  |
| tokengenJob.hostAliases | list | `[]` | hostAliases to add |
| tokengenJob.image.pullSecrets | list | `[]` | Optional list of imagePullSecrets. Overrides `tempo.image.pullSecrets` |
| tokengenJob.image.registry | string | `nil` | The Docker registry for the tokengenJob image. Overrides `tempo.image.registry` |
| tokengenJob.image.repository | string | `nil` | Docker image repository for the tokengenJob image. Overrides `tempo.image.repository` |
| tokengenJob.image.tag | string | `nil` | Docker image tag for the tokengenJob image. Overrides `tempo.image.tag` |
| tokengenJob.initContainers | list | `[]` |  |
| tokengenJob.storeTokenInSecret | bool | `false` |  |
| traces.jaeger.grpc.enabled | bool | `false` | Enable Tempo to ingest Jaeger gRPC traces |
| traces.jaeger.grpc.receiverConfig | object | `{}` | Jaeger gRPC receiver config |
| traces.jaeger.thriftBinary.enabled | bool | `false` | Enable Tempo to ingest Jaeger Thrift Binary traces |
| traces.jaeger.thriftBinary.receiverConfig | object | `{}` | Jaeger Thrift Binary receiver config |
| traces.jaeger.thriftCompact.enabled | bool | `false` | Enable Tempo to ingest Jaeger Thrift Compact traces |
| traces.jaeger.thriftCompact.receiverConfig | object | `{}` | Jaeger Thrift Compact receiver config |
| traces.jaeger.thriftHttp.enabled | bool | `false` | Enable Tempo to ingest Jaeger Thrift HTTP traces |
| traces.jaeger.thriftHttp.receiverConfig | object | `{}` | Jaeger Thrift HTTP receiver config |
| traces.kafka | object | `{}` | Enable Tempo to ingest traces from Kafka. Reference: https://github.com/open-telemetry/opentelemetry-collector-contrib/tree/main/receiver/kafkareceiver |
| traces.otlp.grpc.enabled | bool | `false` | Enable Tempo to ingest Open Telemetry gRPC traces |
| traces.otlp.grpc.port | int | `4317` | Default OTLP gRPC port |
| traces.otlp.grpc.receiverConfig | object | `{}` | gRPC receiver advanced config |
| traces.otlp.http.enabled | bool | `false` | Enable Tempo to ingest Open Telemetry HTTP traces |
| traces.otlp.http.receiverConfig | object | `{}` | HTTP receiver advanced config |
| traces.zipkin.enabled | bool | `false` | Enable Tempo to ingest Zipkin traces |
| traces.zipkin.receiverConfig | object | `{}` | Zipkin receiver config |
| useExternalConfig | bool | `false` | Configuration is loaded from the secret called 'externalConfigSecretName'. If 'useExternalConfig' is true, then the configuration is not generated, just consumed.  Top level keys for `tempo.yaml` and `overrides.yaml` are to be provided by the user. |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.14.2](https://github.com/norwoodj/helm-docs/releases/v1.14.2)
