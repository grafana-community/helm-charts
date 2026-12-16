# Migrating Loki Chart Configuration to 23.0.0

Chart `23.0.0` replaces the legacy templated/builder configuration pipeline with native top-level `config`, per-role `<component>.config`, generated-object metadata (`configStorage`), and explicit external object references (`existingConfig`).

## Security and credential handling

- Prefer exporting the chart-rendered mounted ConfigMap/Secret file over dumping Loki's expanded in-memory runtime config, which expands environment variables.
- Inspect exports for credentials before sharing and never commit unredacted exports.
- ConfigMaps do not encrypt secrets, and Secret base64 encoding is not encryption. Use environment-variable placeholders (`${VAR}`) with pod `extraEnvFrom` Secret references where possible.
- External owners are responsible for external object lifecycle, RBAC, credential rotation, and pod restarts after in-place content updates.

## Removed and moved inputs

| Old input | 23.0.0 replacement |
| --- | --- |
| `loki.config`, `loki.structuredConfig` | Top-level `config` (shared) and `<component>.config` (role differences). |
| `<component>.structuredConfig` | `<component>.config`. |
| `loki.analytics`, `loki.auth_enabled`, `loki.block_builder`, `loki.bloom_build`, `loki.bloom_gateway`, `loki.compactor`, `loki.compactor_grpc_client`, `loki.distributor`, `loki.frontend`, `loki.frontend_worker`, `loki.index_gateway`, `loki.ingester`, `loki.ingester_client`, `loki.limits_config`, `loki.operational_config`, `loki.pattern_ingester`, `loki.querier`, `loki.query_range`, `loki.query_scheduler`, `loki.server`, `loki.storage_config`, `loki.tracing` | Move each native subtree to the same key under `config` or `<component>.config`. |
| `loki.commonConfig`, `loki.schemaConfig`, `loki.rulerConfig` | `config.common`, `config.schema_config`, `config.ruler`. |
| `loki.memberlistConfig`, `loki.extraMemberlistConfig` | `config.memberlist`. |
| `loki.storage` | Export rendered native `config.common.storage` and `config.storage_config` (plus `config.ruler.storage` if used). |
| `loki.useTestSchema`, `loki.testSchemaConfig` | Supply explicit native `config.schema_config` and storage settings. |
| `loki.configStorageType` | `configStorage.kind` (`ConfigMap` or `Secret`). |
| Matching `loki.generatedConfigObjectName` and `loki.configObjectName` | `configStorage.name` (literal base name; empty uses `loki.name`). |
| External `loki.configObjectName` | `existingConfig: { kind, name, key }` (global or per component). |
| `loki.ui` | Native `config.ui`, workload control `ui.enabled`, and gateway proxy `gateway.ui.enabled`. |
| `loki.tenants` | `gateway.tenants`. |
| `loki.logline` | Native `config.logline` (or `<component>.config.logline`). |
| `lokiCanary.tenant.password`, `monitoring.selfMonitoring.tenant` | Explicit `lokiCanary.tenant.name` (now defaults to `""`) and `lokiCanary.basicAuth.{username,password}`. |
| `migrate.fromDistributed.*` | Explicit complete `config.memberlist.join_members` list. |
| `tableManager.retention_deletes_enabled`, `tableManager.retention_period` | Native `config.table_manager.retention_deletes_enabled` and `config.table_manager.retention_period`. |

Retained unchanged: `loki.runtimeConfig` (separate reloadable file at `/etc/loki/runtime-config/runtime-config.yaml`) and Kubernetes-facing `loki.*` workload controls (`image`, `podAnnotations`, `service`, etc.).

## Migration procedure (generated configuration)

1. Save your current release values and rendered manifests (`helm get values`, `helm get manifest`).
2. Export every distinct mounted `config.yaml` from the old release's generated ConfigMap(s) or Secret(s) and review associated CLI `extraArgs`, environment variables, and mounted files.
3. Escape any literal Go-template braces intended for Loki (for example ruler alert templates) once for Helm's single `tpl` pass, or manage the file externally via `existingConfig`.
4. Review copied service/discovery hostnames—literal exported names may be tied to the original release name and namespace.
5. Check `singleBinary.replicas` against your live pod count (default is now `1`; explicit `0` now renders `spec.replicas: 0`).
6. Validate the rendered configuration with your target Loki binary (`-verify-config`) before running `helm upgrade`.
7. Expect a one-time workload rollout on the first upgrade due to canonical YAML serialization and checksum alignment; StatefulSet names, selectors, and PVC identities remain preserved.

## Generated-to-external ownership transition

1. Save old release values/manifests and identify chart-owned configuration objects.
2. Export the mounted role files following the credential-handling rules above and create separately managed copies under **different names** (do not attempt same-name adoption during upgrade).
3. Verify each external object and key satisfies the external contract: standard ports (`3100`, `9095`, `7946`), `/etc/loki/config/config.yaml`, `/var/loki`, and compatible `ui.enabled` / `runtime_config.file` settings.
4. Upgrade with `existingConfig` pointing to the external copies, keeping old values and external copies through your rollback window.
5. If rolling back, restore and verify the previous release before removing any referenced external objects.
