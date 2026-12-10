# Upgrade guide

## v4.4 → v4.5

### Memcached liveness defaults to TCP on the client port

The shared memcached cluster and the dedicated bloom, parquet-footer, frontend-search,
and parquet-page clusters use a TCP liveness probe on `client` (11211) when no handler is
configured. The probe needs no executable in the image. Its timing fields are unchanged,
including `failureThreshold: 6`. Readiness continues to use TCP.

Upgrading changes the pod template of each enabled memcached StatefulSet that uses the
default handler and rolls its pods. Restarted pods lose their in-memory cache contents,
which can temporarily increase backend traffic.

To retain the process check, configure it explicitly before upgrading:

```yaml
memcached:
  livenessProbe:
    exec:
      command: [pgrep, memcached]
```

Apply the same override under each enabled dedicated cache section: `memcachedBloom`,
`memcachedParquetFooter`, `memcachedFrontendSearch`, and `memcachedParquetPage`.
The selected image must provide `pgrep`. Existing explicit `exec`, `tcpSocket`, `httpGet`,
and `grpc` handlers remain unchanged; they replace the default without requiring `null`
values, including when configured in an umbrella chart. Remove the explicit handler to
return to the TCP default. Set the whole `livenessProbe` to `null` to omit the probe.

## v4.0 → v4.1

### The default liveness probe calls `/status/version` instead of `/ready`

`defaults.livenessProbe.httpGet.path` is now `/status/version`, which answers as soon as the
HTTP server is up. `/ready` also fails while a component is healthy but not ready for traffic,
such as a live-store replaying its WAL and catching up with Kafka, or a query-frontend with no
querier connected, so the liveness probe restarted those pods. The readiness probe is unchanged and
still calls `/ready`. If you added a `startupProbe` or raised the liveness `initialDelaySeconds` or
`failureThreshold` to work around these restarts, you can remove it.

To keep the previous behavior, set the path back at the `tempo` or component level:

```yaml
tempo:
  livenessProbe:
    httpGet:
      path: /ready
```

### The memcached exporter sidecar has liveness and readiness probes

When `memcachedExporter.enabled` is `true`, the `exporter` container of every memcached
StatefulSet now has liveness and readiness probes on `/metrics`, configured with
`memcachedExporter.livenessProbe` and `memcachedExporter.readinessProbe`. Partial overrides
inherit the default fields. Set `enabled: false` on either probe to disable it, including from
an umbrella chart, for example `memcachedExporter.livenessProbe.enabled: false`.

To switch handler types, explicitly clear the default `httpGet` handler:

```yaml
memcachedExporter:
  livenessProbe:
    httpGet: null
    tcpSocket:
      port: http-metrics
```

For an umbrella chart, pass the deletion explicitly with
`--set tempo-distributed.memcachedExporter.livenessProbe.httpGet=null`. Helm drops a `null`
set in the parent chart's default `values.yaml`. Use the dependency's alias in place of
`tempo-distributed` if one is configured.

The memcached pods roll once on upgrade.

## v3.30 → v4.0

### Pods run with the `RuntimeDefault` seccomp profile and `runAsNonRoot`

`tempo.podSecurityContext` now sets `runAsNonRoot: true` and `seccompProfile.type: RuntimeDefault`
next to `fsGroup: 1000`, and `tempo.securityContext` adds `seccompProfile.type: RuntimeDefault`.
Together with the existing container defaults, the pods of every Tempo component, the gateway,
memcached and the memcached exporter now pass the `restricted`
[Pod Security Standard](https://kubernetes.io/docs/concepts/security/pod-security-standards/).
The UID, GID and `fsGroup` stay at 1000, so the ownership of existing volumes does not change.

**Upgrading to 4.0 rolls every Tempo, gateway and memcached pod once**, because the pod templates
change.

Check the following before you upgrade:

- The pod-level `runAsNonRoot: true` also applies to containers that have no security context of
  their own, such as `initContainers` and `extraContainers` you add to a component. A container
  whose image runs as root, with no numeric `runAsUser`, now fails to start with
  `container has runAsNonRoot and image will run as root`. Give such a container its own
  `securityContext.runAsUser`, or set `tempo.podSecurityContext.runAsNonRoot: false`.
- Container-level seccomp profiles take precedence over pod-level profiles. If you set a custom
  profile in `tempo.podSecurityContext.seccompProfile`, also set it in
  `tempo.securityContext.seccompProfile`. For a component-specific profile, set
  `<component>.containerSecurityContext.seccompProfile` as part of its complete container
  security context.
- A component-level `podSecurityContext` or `containerSecurityContext` replaces the `tempo.*`
  value as a whole, as before. If you set one, add `runAsNonRoot` and `seccompProfile` to it
  yourself to get the same result.
- The gateway, memcached and the memcached exporter only read `tempo.podSecurityContext` and
  `tempo.securityContext`.
- The opt-in parts of the chart are not covered yet and still fail the `restricted` profile: the
  `helm test` integration pod (`tests.integration.enabled`), the StatefulSet recreate hook Job
  (`enableStatefulSetRecreationForSizeChange`) and the `grafana-agent-operator` subchart
  (`metaMonitoring.grafanaAgent.installOperator`).
- To keep the previous behaviour, set the new fields to `null`:

  ```yaml
  tempo:
    podSecurityContext:
      runAsNonRoot: null
      seccompProfile: null
    securityContext:
      seccompProfile: null
  ```

## v3.25 → v3.26

### memcached no longer receives `global.extraArgs`

The per-role memcached clusters (`memcachedBloom`, `memcachedParquetFooter`,
`memcachedFrontendSearch`) no longer append `global.extraArgs`, matching the shared `memcached`.
If you relied on `global.extraArgs` to pass a flag to every memcached cluster, set it in each
section's `extraArgs` instead.

## v3.23 → v3.24

### memcached starts with explicit sizing flags

The memcached StatefulSets used to start with no arguments, so memcached ran on its built-in
64 MB of memory, 1 MB maximum item size and 1024 connections, and rejected larger parquet
footers with `SERVER_ERROR object too large for cache`. Each memcached section (`memcached`,
`memcachedBloom`, `memcachedParquetFooter`, `memcachedFrontendSearch`) now has
`allocatedMemory`, `maxItemMemory` and `connectionLimit`, rendered as `-m 1024 -I 5m -c 4096`
by default. The generated cache config sets Tempo's `max_item_size` to match `maxItemMemory`.

Each memcached pod can now use about 1 GB instead of 64 MB. The chart still leaves `resources`
unset, so if a section sets a memory limit, keep it well above `allocatedMemory`, or the pod is
OOM-killed once the cache fills.

If you passed `-m`, `-I` or `-c` (or `--memory-limit`, `--max-item-size`, `--conn-limit`)
through a section's `extraArgs` to work around the old defaults, the render now fails. Move
those values to `allocatedMemory`, `maxItemMemory` and `connectionLimit`. To keep the previous
behaviour, set the three values to `false`.

The memcached pods restart on upgrade because their arguments change. Every Tempo component
also rolls, because the generated `tempo.yaml` gains `max_item_size` and its config checksum
changes.

## v3.22 → v3.23

### `helm.sh/chart` and `app.kubernetes.io/version` are no longer pod labels

Pod templates no longer carry `helm.sh/chart` or `app.kubernetes.io/version`, so a
chart release that changes neither the configuration nor the image no longer restarts
any pod. Both labels remain on the objects themselves, so
`kubectl get statefulset -L helm.sh/chart` is unaffected.

**Upgrading to 3.23 rolls every Tempo and memcached pod once.** The gateway pods are
not restarted.

If you group metrics by pod label (`kube_pod_labels` joined on `label_helm_sh_chart`
or `label_app_kubernetes_io_version`, for example), those series stop being populated
for Tempo pods. Use the object-level labels, or add the values you need through
`global.podLabels`, `tempo.podLabels` or a component `podLabels` block.

### memcached pod labels

The memcached StatefulSets, including the per-role `bloom`, `frontend-search` and
`parquet-footer` clusters, move from `tempo.labels` to `tempo.podLabels` for their pod
templates, which is what the other workloads already used. In practice their pod
templates lose `global.labels` (which `values.yaml` documents as not applying to pods)
and gain `global.podLabels`. Their selector keys, `app.kubernetes.io/name`,
`app.kubernetes.io/instance` and `app.kubernetes.io/component`, are unchanged, so the
immutable selectors still match.

## v3.20 → v3.21

### Stateless components default to soft anti-affinity

The default `affinity` for `distributor`, `querier`, `queryFrontend`, `gateway` and
`enterpriseFederationFrontend` changes from hard node / soft zone anti-affinity to soft node /
soft zone anti-affinity, matching `backendWorker` and `backendScheduler`. Replicas still spread
across nodes and zones when capacity allows, but a scale-up no longer needs a free node for
every replica.

This only affects installs that use the default values. To keep the previous behaviour, copy
the component's `affinity` block from the
[3.20.0 `values.yaml`](https://github.com/grafana-community/helm-charts/blob/tempo-distributed-3.20.0/charts/tempo-distributed/values.yaml).
For example, the previous querier default was:

```yaml
querier:
  affinity: |
    podAntiAffinity:
      requiredDuringSchedulingIgnoredDuringExecution:
        - labelSelector:
            matchLabels:
              {{- include "tempo.selectorLabels" (dict "ctx" . "component" "querier" "memberlist" true) | nindent 10 }}
          topologyKey: kubernetes.io/hostname
      preferredDuringSchedulingIgnoredDuringExecution:
        - weight: 100
          podAffinityTerm:
            labelSelector:
              matchLabels:
                {{- include "tempo.selectorLabels" (dict "ctx" . "component" "querier" "memberlist" true) | nindent 12 }}
            topologyKey: topology.kubernetes.io/zone
```

The selector labels differ per component (for example, only some components pass
`"memberlist" true`), so copy each block from the 3.20.0 `values.yaml` rather than renaming
the component in this example.

## v3.19 → v3.20

### StatefulSet recreate hook image configured via `defaults.statefulSetRecreateJob.image`

The pre-upgrade Job created when `persistence.enableStatefulSetRecreationForSizeChange` is enabled now configures its image through `defaults.statefulSetRecreateJob.image` (`registry: registry.k8s.io`, `repository: kubectl`, `tag: null` defaulting to the cluster version as `vMAJOR.MINOR.PATCH`). `global.image.registry` no longer applies to this hook image; set `defaults.statefulSetRecreateJob.image.registry` if you mirror images through a private registry.

## v3.18 → v3.19

### `ingest.kafka.sasl.username` is honored when `ingest.kafka.sasl.existingSecret` is set

For `PLAIN`, `SCRAM-SHA-256` and `SCRAM-SHA-512`, setting `ingest.kafka.sasl.username` alongside `ingest.kafka.sasl.existingSecret` now renders `sasl_username` in `tempo.yaml` and reads only the password from the Secret (for example with Strimzi `KafkaUser` Secrets). Previously `username` was ignored when `existingSecret` was set.

If your values set both `ingest.kafka.sasl.username` and `ingest.kafka.sasl.existingSecret` and you want the username to keep coming from the Secret (`usernameKey`), clear `ingest.kafka.sasl.username`. Setting both `ingest.kafka.sasl.password` and `ingest.kafka.sasl.existingSecret` now fails at render time.

## v3.11 → v3.12

### Probes are deep-merged across `defaults`, `tempo` and the component

`livenessProbe`, `readinessProbe` and `startupProbe` are now resolved by deep-merging
`defaults.<probe>`, `tempo.<probe>` and `<component>.<probe>`, in that order, instead of
using the first non-empty one. The chart's default probes moved from `tempo.*` to
`defaults.*`; the rendered default probes are unchanged.

A probe accepts one handler (`httpGet`, `tcpSocket`, `exec`, `grpc`). When a level sets a
handler of a different type than the one it inherits, the inherited handler is dropped;
a handler of the same type is merged field by field. Setting a top-level probe field to
`null` removes the inherited value.

Helm drops `null` values set in a parent chart's own `values.yaml`, so from an umbrella
chart, override an inherited field with its Kubernetes default instead (e.g.
`initialDelaySeconds: 0`).

To disable a probe, set `enabled: false` on it at any level, for example
`distributor.livenessProbe.enabled: false`. A higher level can set `enabled: true` to restore
the inherited probe.

This changes rendered probes in two cases:

- A component probe that sets only some fields now inherits the rest. For example,
  `distributor.livenessProbe: {httpGet: {path: /ready, port: http-metrics}}` previously
  rendered without `initialDelaySeconds` and `timeoutSeconds`; it now inherits `60` and `5`
  from `defaults.livenessProbe`.
- Setting `tempo.livenessProbe: null` (or `readinessProbe`) no longer removes the probe.
  Set `tempo.livenessProbe.enabled: false` instead.

## v3.9 → v3.10

### live-store data volume renamed to `data`

The live-store's data volume is now named `data` (it was `tempo-live-store-store`), so
that the volume name matches the PVC name when `liveStore.persistence.enabled` is set.
The mount path is unchanged (`/var/tempo`), and with persistence disabled this is only an
`emptyDir` rename.

If you reference the old volume name in `liveStore.extraVolumeMounts` or
`liveStore.extraContainers`, update it to `data`.

### Turning live-store persistence off on an existing install

The note on turning persistence off from v3.8 → v3.9 also applies to `liveStore`. With
zone-aware replication, orphan-delete each zone StatefulSet:

```bash
kubectl delete statefulset <release>-tempo-live-store --cascade=orphan
# zone-aware replication:
kubectl delete statefulset <release>-tempo-live-store-zone-<zone> --cascade=orphan
```

## v3.8 → v3.9

### backend-scheduler data volume renamed to `data`

The backend-scheduler's data volume is now named `data` (it was
`tempo-backend-scheduler-store`), so that the volume name matches the PVC name when
`backendScheduler.persistence.enabled` is set. The mount path is unchanged
(`/var/tempo`), and with persistence disabled this is only an `emptyDir` rename.

If you reference the old volume name in `backendScheduler.extraVolumeMounts` or
`backendScheduler.extraContainers`, update it to `data`.

### Turning persistence off on an existing install

With `persistence.enableStatefulSetRecreationForSizeChange: true`, a pre-upgrade hook
recreates the StatefulSet when persistence is turned on or the PVC size changes. The hook
only runs when the new StatefulSet has `volumeClaimTemplates`, so it does not cover turning
persistence off or switching to `persistence.inMemory: true`. That upgrade fails with the
immutable-field error. This applies to `backendScheduler` and `metricsGenerator`. Delete the
StatefulSet without its pods before upgrading, and remove the old PVCs once you no longer
need them:

```bash
kubectl delete statefulset <release>-tempo-backend-scheduler --cascade=orphan
```

## v2.x → v3.0 (Tempo 3.0)

Tempo 3.0 replaces the ingester-based write path with a Kafka-backed architecture.
This is a **breaking change** for microservices-mode deployments.

### Grafana Enterprise Tempo

Enterprise Tempo (GE) is in maintenance mode and is no longer maintained in this
chart. Enterprise templates (`admin-api`, `enterprise-gateway`,
`enterprise-federation-frontend`, `provisioner`, `tokengen`) have been removed. For enterprise deployments, use the
[grafana/helm-charts](https://github.com/grafana/helm-charts) repository.

### Config migration tool

The `tempo-cli migrate config` command converts a Tempo 2.x config file to 3.0
format — it removes the `ingester`, `compactor`, and `metrics_generator_client`
blocks and adds the `ingest:` block:

```bash
tempo-cli migrate config \
  --kafka-address=<KAFKA_BROKER_ADDRESS> \
  --kafka-topic=<KAFKA_TOPIC> \
  old-config.yaml > new-config.yaml
```

Review the output before deploying. For the full list of options see the
[Tempo CLI reference](https://grafana.com/docs/tempo/latest/operations/tempo_cli/#migrate-config-command).

### Architecture changes

| Component | Status in 3.0 |
|-----------|--------------|
| ingester | Removed |
| compactor | Removed (replaced by backend-scheduler + backend-worker) |
| block-builder | **New** — consumes from Kafka, writes blocks to object storage |
| live-store | **New** — consumes from Kafka, serves recent-data queries |
| backend-scheduler | Already in chart, now required |
| backend-worker | Already in chart, now required |
| distributor | Unchanged — now writes to Kafka instead of ingesters |
| querier, query-frontend | Unchanged |

For a detailed explanation of the new architecture see the
[Tempo documentation](https://grafana.com/docs/tempo/latest/introduction/architecture/).

### Prerequisites

- A running **Kafka-compatible broker** reachable from the cluster
  (Apache Kafka, Redpanda, WarpStream, etc.). Kafka is not bundled in this chart.
- Block format **vParquet4 or later** in your existing deployment. If you are on
  an older format, upgrade the block format before migrating.
- Review the upstream
  [Migrate from Tempo 2.x to 3.0](https://grafana.com/docs/tempo/latest/set-up-for-tracing/setup-tempo/upgrade/)
  guide for detailed steps including the parallel-deployment migration path.

### Required values changes

```yaml
# Disable the ingester (removed in Tempo 3.0)
ingester:
  enabled: false

# Enable the new write path
backendScheduler:
  enabled: true

blockBuilder:
  enabled: true
  # replica count must equal your Kafka partition count
  replicas: 3

liveStore:
  enabled: true
  # replica count must equal your Kafka partition count
  replicas: 3

# Point Tempo at your Kafka broker
ingest:
  kafka:
    address: "<kafka-broker>:9092"
    topic: tempo-traces
    auto_create_topic_enabled: true
    auto_create_topic_default_partitions: 3
```

### Migration path

Grafana recommends a **parallel-deployment** migration: run Tempo 2.x and 3.0
side by side pointing at the same object storage, switch traffic, then
decommission 2.x. See the upstream migration guide for detailed steps.

During the parallel period, disable compaction in the 3.0 deployment so only
one compaction system writes to shared storage:

```yaml
overrides:
  defaults:
    compaction:
      compaction_disabled: true
```

Remove this override after the 2.x deployment is decommissioned.

### Block-builder and live-store replica count

Both block-builder and live-store must have exactly **one replica per Kafka
partition**. If you use `ingest.kafka.auto_create_topic_enabled: true`, set
`ingest.kafka.auto_create_topic_default_partitions` to the desired partition
count and set `blockBuilder.replicas` and `liveStore.replicas` to match.

### Live-store headless service name (planned change in 4.0.0)

The flat live-store StatefulSet sets `spec.serviceName: live-store`, which
matches no Service in the release. `spec.serviceName` names the headless Service
that governs the pod DNS names: the controller copies it into the `subdomain` of
every pod, which produces the record
`<pod>.<serviceName>.<namespace>.svc.<clusterDomain>`. With a name that matches
no Service, the live-store pods have no resolvable DNS name.

Nothing in the chart depends on that record today. The live-stores join the ring
through the `gossip-ring` Service, and queriers reach them by the addresses in
the ring, so the wrong name has no effect. Zone-aware live-stores already use
the correct name, `<release>-tempo-live-store`, because the rollout-operator
scale-down webhook addresses the pods through it.

`spec.serviceName` is immutable, so correcting it on the flat StatefulSet needs
the object to be recreated. Chart 4.0.0 will make the change. Prepare for it
with:

```bash
kubectl delete statefulset <release>-tempo-live-store --cascade=orphan
```

The pods keep running while Helm recreates the StatefulSet on the next upgrade.

### Legacy overrides format

Tempo 3.0 disables the legacy flat overrides format by default. If your
deployment uses it, add `enable_legacy_overrides: true` to the `overrides`
block temporarily and migrate using
`tempo-cli migrate overrides-config`. See the
[overrides configuration reference](https://grafana.com/docs/tempo/latest/configuration/#overrides).

### dnsConfigOverides removed

The misspelled, per-component `dnsConfigOverides` key (`backendScheduler`,
`backendWorker`) is removed. Use the plain `dnsConfig` key instead, either
per component or chart-wide via `defaults.dnsConfig` / `tempo.dnsConfig`:

```yaml
# Before
backendScheduler:
  dnsConfigOverides:
    enabled: true
    dnsConfig:
      options:
        - name: ndots
          value: "3"

# After
backendScheduler:
  dnsConfig:
    options:
      - name: ndots
        value: "3"
```

### Built-in MinIO subchart removed

The built-in MinIO subchart is gone. The `minio` value is no longer a chart
dependency, and setting `minio.enabled: true` now fails the render with a
message pointing here. Tempo must be configured against an externally managed
S3-compatible object store via `storage.trace.s3`.

If you never used the built-in MinIO (the default was `minio.enabled: false`),
just delete any leftover `minio:` block from your values and upgrade.

#### Keeping your existing built-in MinIO running

If you relied on `minio.enabled: true`, a plain `helm upgrade` would garbage
collect the MinIO `Deployment`, `Service`, `Secret`, and **`PersistentVolumeClaim`**,
because they are no longer part of the rendered release; that destroys your trace
data along with them.

To upgrade without losing the running MinIO, detach those objects from the Helm
release first, the same idea as `kubectl delete --cascade=orphan`. Annotate them
with `helm.sh/resource-policy: keep` *before* upgrading. Helm then skips deleting
anything carrying that annotation when it disappears from the manifest, leaving
MinIO running as a now-unmanaged deployment with its PVC and data intact.

```bash
# RELEASE and NAMESPACE are your existing tempo-distributed install.
for kind in deployment service secret pvc serviceaccount; do
  kubectl -n "$NAMESPACE" annotate "$kind" \
    -l app=minio,release="$RELEASE" \
    helm.sh/resource-policy=keep --overwrite
done
```

Verify the annotation landed on every MinIO object (especially the PVC) before
proceeding:

```bash
kubectl -n "$NAMESPACE" get deploy,svc,secret,pvc,sa -l app=minio,release="$RELEASE" \
  -o jsonpath='{range .items[*]}{.kind}/{.metadata.name}: {.metadata.annotations.helm\.sh/resource-policy}{"\n"}{end}'
```

Then remove the `minio:` block from your values, point Tempo at the surviving
MinIO Service, and upgrade:

```yaml
storage:
  trace:
    backend: s3
    s3:
      bucket: tempo-traces
      # Service kept from the old subchart, e.g. <release>-minio.<namespace>.svc:9000
      endpoint: <release>-minio.<namespace>.svc.cluster.local:9000
      access_key: <key>
      secret_key: <secret>
      insecure: true   # drop once TLS is configured
```

The orphaned MinIO is no longer upgraded or reconfigured by this chart. Migrate
to a dedicated MinIO release (`helm install minio minio/minio`) or another
S3-compatible store when convenient; the data lives in the retained PVC and can
be re-mounted or copied out with `mc mirror`.

#### Migrating to a fresh external store instead

If you would rather start clean on external storage, deploy MinIO (or any
S3-compatible store) separately and configure `storage.trace.s3` as above. Old
blocks in the previous bucket can be backfilled with `mc mirror` or
`tempo-cli` if you need to retain history.

### Removed config fields

The following fields are no longer emitted in `tempo.yaml`:

- `ingester.*`
- `ingester_client.*`
- `compactor.*` (when `backendScheduler.enabled: true`)
- `metrics_generator_client.*`

Remove any corresponding overrides from your values files.
