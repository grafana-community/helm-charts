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

## Configuration contract and boundaries

- **Deterministic `tpl` expressions only:** `config` and `<component>.config` are evaluated once per render in a normalized release-root context. Avoid nondeterministic expressions (random values, clocks, cluster `lookup`, or context mutation), which can cause emitted object bytes and pod `checksum/config` to diverge. Avoid templated map keys that collide with existing literal keys (Go's `fromYaml` collapses duplicate keys silently).
- **Generated object names and multi-release namespaces:** Generated objects preserve the default base name `loki.name` (default `loki`, plus `-<roleId>` for overrides). When deploying multiple Loki releases in the same namespace, set distinct literal `configStorage.name` values (for example `configStorage.name: loki-team-a`).
- **Listener protocol and path limits:** Standard plain HTTP/gRPC listeners and default paths are supported in `23.0.0`. Non-empty `server.http_tls_config`, `server.grpc_tls_config`, and `server.http_path_prefix` are rejected for generated configs (client/storage TLS is unaffected).
- **Chart-owned CLI flags:** The chart owns `-config.file`, `-config.expand-env`, `-target`, `-memberlist.advertise-addr`, `-memberlist.advertise-port`, and listener port/TLS/prefix flags. Native `memberlist.advertise_addr` is overridden by the pod-IP CLI flag; a conflicting native `memberlist.advertise_port` is rejected.

## Operational verification checklist (staging cluster)

Before promoting a `23.0.0` upgrade to production, verify the following runtime gates in a staging cluster:

1. **Upgrade & rollback with retained PVCs**: upgrade from `22.x` to `23.0.0`, confirm existing PVCs remain bound with unchanged StatefulSet names/selectors, and verify `helm rollback` restores the previous release cleanly.
2. **Memberlist SRV peer joining**: confirm pods join the memberlist ring via `dnssrvnoa+_tcp._tcp.<memberlist-svc>...` under both default ports and any custom shared or mixed generated/external ports.
3. **Selective role rollout**: modify a single `<component>.config` override and confirm only that role's `checksum/config` and pods roll.
4. **Runtime config reload isolation**: update `loki.runtimeConfig` and confirm Loki reloads runtime overrides without changing the main `checksum/config` or restarting pods.
5. **External rotation & ownership transition**: if using `existingConfig`, confirm pods mount the projected key, external content updates take effect after owner-coordinated restart, and rollback retains access to the previous configuration object.

