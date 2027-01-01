# Migrating Loki Chart Configuration to 23.0.0

Chart `23.0.0` replaces the legacy templated/builder configuration pipeline with native top-level `config` / `extraConfig`, per-role `<component>.config` / `<component>.extraConfig`, generated-object metadata (`configStorage`), and explicit external object references (`existingConfig`).

> **Warning — Memcached caches are now disabled by default:** `chunksCache.enabled` and `resultsCache.enabled` changed from `true` to `false`. Upgrading without explicitly setting `chunksCache.enabled: true` and/or `resultsCache.enabled: true` will **delete the memcached StatefulSets and Services** and disable caching. When enabled, the chart auto-wires `memcached_client.addresses`; move any custom client tuning (`batch_size`, `parallelism`, `timeout`, `default_validity`, `writeback_*`) into native `config.chunk_store_config` and `config.query_range.results_cache`.

## Security and credential handling

- Prefer exporting the chart-rendered mounted ConfigMap/Secret file over dumping Loki's expanded in-memory runtime config, which expands environment variables.
- Inspect exports for credentials before sharing and never commit unredacted exports.
- ConfigMaps do not encrypt secrets, and Secret base64 encoding is not encryption. Use environment-variable placeholders (`${VAR}`) with pod `extraEnvFrom` Secret references where possible.
- External owners are responsible for external object lifecycle, RBAC, credential rotation, and pod restarts after in-place content updates.

## Removed and moved inputs

| Old input | 23.0.0 replacement |
| --- | --- |
| `loki.config`, `loki.structuredConfig` | Top-level `config` / `extraConfig` (shared) and `<component>.config` / `<component>.extraConfig` (role differences). |
| `<component>.structuredConfig` | `<component>.config` (or `<component>.extraConfig` for conditional YAML). |
| `loki.analytics`, `loki.auth_enabled`, `loki.block_builder`, `loki.bloom_build`, `loki.bloom_gateway`, `loki.compactor`, `loki.compactor_grpc_client`, `loki.distributor`, `loki.frontend`, `loki.frontend_worker`, `loki.index_gateway`, `loki.ingester`, `loki.ingester_client`, `loki.limits_config`, `loki.operational_config`, `loki.pattern_ingester`, `loki.querier`, `loki.query_range`, `loki.query_scheduler`, `loki.server`, `loki.storage_config`, `loki.tracing` | Move each native subtree to the same key under `config` or `<component>.config`. |
| `loki.commonConfig`, `loki.schemaConfig`, `loki.rulerConfig` | `config.common`, `config.schema_config`, `config.ruler`. |
| `loki.memberlistConfig`, `loki.extraMemberlistConfig` | `config.memberlist`. |
| `loki.storage` | Export rendered native `config.common.storage` and `config.storage_config` (plus `config.ruler.storage` if used). Set `config.storage_config.use_thanos_objstore` explicitly (`false` for legacy S3, `true` for Thanos object store) so configs behave identically on Loki 3 and Loki 4. |
| `loki.useTestSchema`, `loki.testSchemaConfig` | Supply explicit native `config.schema_config` and storage settings. |
| `loki.configStorageType` | `configStorage.kind` (`ConfigMap` or `Secret`). |
| Matching `loki.generatedConfigObjectName` and `loki.configObjectName` | `configStorage.name` (literal base name; empty uses `loki.name`). |
| External `loki.configObjectName` | `existingConfig: { kind, name, key }` (global or per component). |
| `loki.ui` | Native `config.ui.enabled` (also appends `,ui` to `-target=` on eligible workloads) and gateway proxy `gateway.ui.enabled`. |
| `loki.logline` | Native `config.logline` (or `<component>.config.logline`, Loki 4.0+ only). |
| `chunksCache.*` / `resultsCache.*` Loki client keys (`addresses`, `batchSize`, `parallelism`, `timeout`, `defaultValidity`, `writeback*`, `l2ChunkCacheHandoff`) | When caches are enabled, the chart auto-wires `memcached_client.addresses`; configure all other memcached client settings natively in `config.chunk_store_config` and `config.query_range.results_cache` (any `addresses` set in `config` wins). Both caches now default to `enabled: false`. |
| `migrate.fromDistributed.*` | Explicit complete `config.memberlist.join_members` list. |
| `tableManager.retention_deletes_enabled`, `tableManager.retention_period` | Native `config.table_manager.retention_deletes_enabled` and `config.table_manager.retention_period`. |

Retained unchanged: `loki.runtimeConfig` (separate reloadable file at `/etc/loki/runtime-config/runtime-config.yaml`), `loki.tenants`, `lokiCanary`, `singleBinary.replicas`, and Kubernetes-facing `loki.*` workload controls (`image`, `podAnnotations`, `service`, `dnsConfig`, etc.).

## Migration procedure (generated configuration)

1. Save your current release values and rendered manifests (`helm get values`, `helm get manifest`).
2. Export every distinct mounted `config.yaml` from the old release's generated ConfigMap(s) or Secret(s) and review associated CLI `extraArgs`, environment variables, and mounted files.
3. Escape any literal Go-template braces intended for Loki (for example ruler alert templates) once for Helm's `tpl` pass, or manage the file externally via `existingConfig`. Use `extraConfig` / `<component>.extraConfig` when you need conditional YAML blocks or loops.
4. Review copied service/discovery hostnames—literal exported names may be tied to the original release name and namespace.
5. Validate the rendered configuration with your target Loki binary (`-verify-config`) before running `helm upgrade`.
6. Expect a one-time workload rollout on the first upgrade due to canonical YAML serialization and checksum alignment; StatefulSet names, selectors, and PVC identities remain preserved.

## Generated-to-external ownership transition

1. Save old release values/manifests and identify chart-owned configuration objects.
2. Export the mounted role files following the credential-handling rules above and create separately managed copies under **different names** (do not attempt same-name adoption during upgrade).
3. Verify each external object and key mounts cleanly at `/etc/loki/config/config.yaml` and matches your Services/probes.
4. Upgrade with `existingConfig` pointing to the external copies, keeping old values and external copies through your rollback window.
5. If rolling back, restore and verify the previous release before removing any referenced external objects.

## Notes on rendering & naming

- **Deterministic `tpl` expressions:** `config`, `extraConfig`, `<component>.config`, and `<component>.extraConfig` are each evaluated with `tpl` and merged in precedence order. Avoid nondeterministic expressions (random values, clocks, cluster `lookup`), which can cause emitted object bytes and pod `checksum/config` to diverge.
- **Generated object names in shared namespaces:** Generated objects preserve the default base name `loki.name` (default `loki`, plus `-<roleId>` for overrides). When deploying multiple Loki releases in the same namespace, set distinct `configStorage.name` values (for example `configStorage.name: loki-team-a`).
