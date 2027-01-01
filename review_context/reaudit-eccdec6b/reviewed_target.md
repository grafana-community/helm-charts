# Loki chart: shared and component configuration replacement

- **Author:** titaneric
- **Status:** Author-accepted Major resolution edits applied; independent re-audit pending; implementation not started
- **Date:** 2026-12-15
- **Updated:** 2026-12-16
- **Predecessor:** [Approved drafting context](discussion_summary.md)
- **Upstream discussion:** [PR #1105](https://github.com/grafana-community/helm-charts/pull/1105), [PR #186](https://github.com/grafana-community/helm-charts/pull/186)

## Overview

The main design risk is replacing a complicated configuration system with a different system that is just as difficult to understand. Component-specific configuration is useful, but adding it above all the old configuration inputs would make users learn another set of precedence rules. The replacement must remove those old inputs rather than keep both systems active.

This proposal replaces the Loki Helm chart's application-configuration pipeline in a new major chart version. A shared top-level `config` map uses native Loki configuration keys. Each Loki process component may provide a `config` map containing the settings that differ from the shared configuration. Kubernetes workload controls stay outside application configuration.

The replacement serves users who need different settings for different Loki roles without maintaining complete duplicate configuration files. It also gives users a direct path from Loki's configuration documentation to chart values. An existing example is running classic and Kafka-consuming ingesters side by side, but the interface must not depend on Kafka-specific behavior.

There are two configuration sources: chart-generated configuration and externally managed configuration. An external file is an alternative source, not another merge layer. Helm cannot inspect that file's settings while rendering, so the chart must use a documented integration contract rather than infer behavior from unused shared values.

The author has selected shared port customization for generated roles and fixed standard ports and paths for external roles. Generated roles cannot choose different ports through component overrides. This bounds the work needed to keep application listeners, Kubernetes Services, probes, and discovery addresses aligned.

The author has approved the drafting context, these port choices, rejection of surviving application-map nulls, a private render cache, wiring defaults, and an explicit UI workload control. This document is not yet a complete implementation specification. The exact defaults inventory, supported-Helm evidence, cache lifecycle details, and several existing chart integration fields must be resolved in the implementation plan. No production implementation or public PR changes have been made for this replacement.

## The Problem

The existing chart accepts application configuration through a templated string, structured overrides, and convenience values that translate chart-specific fields into Loki settings. Some settings share the `loki` namespace with Kubernetes workload controls. Users must understand the chart's translation and precedence rules in addition to Loki's own configuration format.

This causes several problems:

1. **The origin of an effective setting is hard to trace.** Changing one values field may interact with generated defaults, another override, or a command-line argument.
2. **Different roles cannot always share one effective file.** During a two-pool ingestion migration, classic ingesters, Kafka consumers, distributors, and readers require different settings. Changing the shared configuration can affect roles that should remain unchanged.
3. **Configuration and Kubernetes wiring can disagree.** A changed listener port or target can leave Services, probes, gateway upstreams, and other components pointing at an incompatible endpoint.
4. **External files cannot support the same inference as generated files.** The chart cannot know their ports, storage settings, tenancy, or UI configuration merely from an object reference.
5. **Configuration processing can change content unintentionally.** Repeated template evaluation, mutation of shared maps, and separately rendered checksums can make one role affect another or cause a checksum to describe different bytes from the mounted file.

The maintainer requested a designed breaking replacement instead of another configuration layer in [the review of PR #1105](https://github.com/grafana-community/helm-charts/pull/1105). The earlier [discussion in PR #186](https://github.com/grafana-community/helm-charts/pull/186) considers native Loki configuration and a hard migration boundary. Neither discussion establishes approval of the API proposed here.

The strongest argument against this replacement is its migration cost. Users must move existing values and verify settings that the chart previously generated for them. A major version is justified only if the new system has fewer active configuration sources, clear source-selection rules, and a migration procedure that preserves existing data and workload identities.

## Goals

### 1. Reduce the number of application-configuration inputs

Provide one native shared map and optional component maps. Remove the legacy application-configuration pipeline in the same major version. Do not retain an old/new toggle or another string-configuration merge path. Give actionable migration errors for removed inputs that remain observable after Helm processes the supplied values.

Success means a user can identify the shared input and the component difference for an effective setting without tracing historical storage or configuration translation helpers.

### 2. Support role differences without changing unrelated roles

Support the Loki process workloads across the chart's deployment modes, including dedicated ruler readers. A component change must not mutate another role's input. Configuration generation and workload generation must agree on which roles are active. Zone-specific workloads may share their role's effective configuration.

Success means a role-only change changes only the intended effective configuration and any workload configuration checksums that actually depend on it.

### 3. Keep generated content and pod checksums aligned

Require agreement between the generated file bytes, pod checksum, and contract checks, without cross-role input mutation. Use copied inputs and one canonical rendering function with a stable context.

The selected private cache makes all consumers reuse the same constructed value through the existing root-context/role boundary. Exactly one construction per generated identity is an internal invariant of that implementation, not a separate end-user capability or performance claim. A deterministic helper invoked more than once is not inherently incorrect; the chosen cache trades explicit argument plumbing for render-state and isolation obligations.

Success means the decoded ConfigMap or Secret file bytes match those hashed for its pod, supported expressions preserve their meaning, and one role cannot change another role's input.

### 4. Bound the application's interface with Kubernetes

For generated roles, use shared numeric HTTP, gRPC, and memberlist ports from the root configuration. Reject component-specific divergence. For external roles, use the approved standard ports and existing mount paths. Resolve the destination role's source before selecting its known ports; do not require evaluation of another role's configuration to discover them.

Workload activation must follow declared deployment mode and component controls. The design must explicitly identify chart-owned arguments and other settings that cannot be overridden without breaking Kubernetes wiring.

Success means the supported configuration shapes produce matching listener expectations, Services, probes, and discovery endpoints. Unknown external content is never treated as if the shared generated configuration described it.

### 5. Make external configuration an explicit supported boundary

Support ConfigMap and Secret references with validated kind, name, and key fields. Keep external references separate from generated-map merging. Do not require a cluster lookup merely to render manifests, and do not generate a content checksum for an external file the chart has not read.

Success means users can understand which object a role mounts, which settings they must supply themselves, and who is responsible for restarts after external content changes.

### 6. Provide a migration that preserves existing deployments' data

Describe how to export every distinct old effective role configuration and review its associated arguments, environment variables, and mounted files. Preserve PVC identities and avoid unrelated resource renaming. Document that exported discovery names may be tied to the original release or namespace.

Success means the major-version upgrade can be reviewed separately from changes to Loki's storage schema, object-store buckets, or ingestion architecture. A YAML export alone is not represented as a complete migration of the old runtime contract.

## Non-Goals

- Maintain both the old application-configuration pipeline and the replacement behind a compatibility switch.
- Redesign every Kubernetes workload setting or change storage schemas, data formats, object-store buckets, or retention policies.
- Implement Kafka provisioning, automate migration wait periods, prove Kafka recovery, or perform partition retirement. Kafka integration remains a later consumer of the generic configuration interface.
- Support arbitrary component-specific listener ports or infer externally managed configuration contents at render time.
- Reimplement Loki's complete configuration semantics or evolving runtime defaults in Helm. Application validity requires checks against the intended Loki binary and runtime inputs.
- Provide arbitrary null deletion across Helm values sources. The selected policy rejects application-map nulls that survive Helm's own processing; it cannot report inputs Helm has already removed.
- Add another whole-document string configuration source to preserve every structural Go-template use case. External files and tooling remain an alternative for those cases.
- Merge the reloadable runtime-configuration lifecycle into the main startup-configuration lifecycle, or make cache, gateway, and canary configuration use the Loki application-map API.

## Open Questions

The architecture choices from the approved drafting context are resolved in the Technical Plan and Detailed Implementation Plan. The remaining questions require implementation or runtime evidence rather than another implicit API choice:

1. Do the visible wiring defaults work across the supported modes without requiring deletion of inherited optional blocks?
2. Do the implemented role cache, normalized template context, and source resolver satisfy their isolation and request-order tests?
3. Does Kubernetes SRV discovery preserve mixed memberlist endpoint ports, and can the intended Loki binaries join those peers?
4. Do the migrated complete configurations pass the intended binary and runtime checks with the selected images, arguments, environments, and files?
5. Do upgrade and rollback verification preserve workload/PVC identities and the existing generated configuration names selected by the author?

The null contract is limited to values the chart receives after Helm processing. No separate Helm-version merge matrix is required, and untested flows must not be presented as verified.

## Technical Plan (Architecture)

The Overview, Problem, Goals, and Non-Goals were approved on 2026-12-15. Subsequent author choices are recorded below. The author approved the technical direction and later accepted the Major resolution edits on 2026-12-16. The detailed contracts and checkpoints below govern a future separately requested implementation; they do not claim runtime verification.

### Configuration sources and the selected port boundary

The shared application input is the native top-level `config` map. Each Loki role has an optional component `config` map. Generated roles use the shared numeric listener ports; a component cannot select a different listener port. External roles use the fixed external contract in the approved drafting context.

The port resolver must select the destination role's configuration source before returning its ports. Generated destinations use the shared configured values. External destinations use HTTP `3100`, gRPC `9095`, and memberlist `7946`. Reading another role's rendered configuration is not part of endpoint discovery.

The main configuration path remains `/etc/loki/config/config.yaml`. The runtime configuration path remains `/etc/loki/runtime-config/runtime-config.yaml`, with a separate reload lifecycle. Existing `/var/loki` mounts and PVC identities must be preserved.

### Established merge rules

The proposed map merge inherits missing component keys, merges maps recursively, and replaces lists. Explicit `false`, `0`, empty strings, and empty lists replace inherited values. An empty map does not erase inherited entries. Merge inputs must be copied so one role cannot change another role's source data.

Shared chart defaults are also subject to Helm's own values processing before this role merge runs. The chart cannot reconstruct values that Helm has already removed.

### Null behavior: experiment and author decision

A scratch Helm chart tested values processing with Helm `v3.22.1+gd6c1a0e`. No repository implementation files were changed for the experiment.

| Input case | Observed values available to the chart template |
|---|---|
| Set a shared chart-default key to null | Helm removed the key. |
| Set a component key to null where the component default is an empty map | The component key survived with a null value. |
| Set a component key in one values file and null it in a later file | The component key survived with a null value in this fixture. |
| Set a shared chart-default key in one file and null it in a later file | Helm removed the key. |
| Supply component `false`, `0`, and an empty list | All three values survived with their native types. |

Evidence is retained at `/private/var/folders/gd/rbnlxh4d7jz721_l4mbbbqvc0000gp/T/opencode/loki-null-design-v46fxx7t/results.json`. These results cover only the tested Helm version and fixture. They do not establish Helm 4 behavior, release upgrades, `--reuse-values`, parent-chart inputs, or every CLI input mechanism.

Two policies are available without introducing an additional patch-list input:

| Policy | Mechanism | Trade-off and failure boundary |
|---|---|---|
| Reject surviving application-map nulls | Report the path of each null still present when the role renderer receives its inputs. Null is not a chart-level deletion operator. | Small contract, but users cannot delete an inherited shared entry through a component override. Defaults and examples must avoid requiring that operation. Nulls already consumed by Helm cannot be reported. |
| Delete keys for surviving component nulls | During the role merge, a component key that is still null removes the corresponding inherited key. Never emit it as YAML null by accident. | Allows selective deletion without another input type, but the operation cannot be guaranteed when Helm consumes the null first. Supported Helm versions and upgrade flows need explicit tests and documented limits before release. |

**Author decision, 2026-12-15:** reject surviving application-map nulls. The renderer reports the affected path and does not implement a null deletion operator. This does not allow it to detect nulls Helm has already removed. Missing component keys inherit, and an empty component map does not clear shared configuration. Optional settings that cannot apply to every role must be placed in the relevant component maps rather than put in the shared map and deleted later.

Null retains a different, explicitly scoped meaning at the external-reference boundary: a null component `existingConfig` inherits the global reference. That reference is not part of the application-map merge.

The defaults and example release gate remains: supported deployment examples must be expressible without deleting inherited application keys. Compatibility claims must be limited to toolchains and flows actually tested; the design does not require every Helm version to produce identical intermediate null values.

#### Clarification: this does not reject Helm's native values processing

There are two different operations:

1. Helm combines chart defaults with user values files and command-line inputs. The chart receives the result. This proposal does not replace that operation.
2. The chart then combines the shared application map with a role's application map. The chart must define what its own merge means.

The observed shared-key removal belongs to the first operation. If Helm has already removed a key, the chart sees an absent key and does not reject an input it cannot see. The earlier experiment is evidence about the tested Helm fixture, not a proposal to intercept Helm's merge or assert identical behavior in every version.

The selected rejection policy applies only when an application-map null is still present at the second operation. Instead of guessing whether that null means deletion, inheritance, or a null value intended for Loki, the chart reports its path. This restricts surviving application-map nulls; it does not disable Helm-native removal that has already happened. In particular, the proposal does not support using a surviving component null to delete a shared application key.

| What reaches the chart's role merge | Meaning under the selected policy |
|---|---|
| A shared key is absent because Helm removed it | No chart error solely because of that removed input; other ordinary validation may still apply. |
| A component key is absent | Inherit the corresponding shared key if it exists. |
| A component key is still null | Report the component path as an unsupported application-map value. |

#### Verification scope for the null contract

The chart should test the contract it owns: missing component keys inherit, surviving nulls receive a path error, and false/zero/empty-list values retain their meaning. It should not add a general Helm-version matrix merely to retest Helm's own merge implementation. The scratch results above are explanatory evidence, not a portable output specification that every Helm version must reproduce.

Record the Helm version for any compatibility claim and run the chart's normal supported-toolchain checks. Do not claim untested upgrade or `--reuse-values` behavior. A difference in which nulls Helm retains is a reason to describe the boundary accurately, not to reconstruct discarded values or add another merge engine. No separate version-specific null test harness is proposed for the contribution.

### One generated artifact per active role: private render cache

The private cache is a selected implementation trade-off, not a claim that deterministic rendering needs a cache or that a benchmark demonstrated a speed benefit. It lets separate object and pod templates request the canonical result through their existing root-context/role inputs, without threading a new rendered-config argument through workload and recreate-job callers.

A pure deterministic helper can also produce equal bytes on separate invocations. The author retained cached reuse after comparing that option and explicit result passing. The cost is mutable render state, initialization, ordering, recursion, and chart-instance isolation tests. Do not portray alternatives as incapable of deterministic correctness.

The cache stores results only while one chart instance renders. It is not a Kubernetes cache service, disk cache, or persistent state between upgrades. Role entries reference immutable generated content or an external object reference. Roles with empty overrides share one generated-content identity; zone workloads reuse their role entry.

Requirements:

- Resolve active role/source/port metadata without evaluating application templates.
- Copy application inputs before merging, template a generated identity once, require a valid YAML map, apply contract checks, and retain final bytes and their checksum together.
- Reuse ready entries; reject recursive resolution of a currently building entry rather than return partial data.
- Store no cache in `.Values`, mutate no application inputs, and share no cache across chart-instance roots or separate renders.
- Use a normalized release-root context independent of the first requesting manifest. Caller-specific template metadata must not affect content.
- External entries contain references and known ports, not generated bytes or fabricated content checksums.
- Supported expressions are pure and deterministic. The chart does not sandbox Helm's function map or claim arbitrary scripts are reproducible.

The Detailed Implementation Plan defines the internal interfaces and test drivers. Tests establish reuse of the constructed value as an implementation property, while user-facing acceptance remains byte agreement, source isolation, and stable supported rendering.

### Shared defaults: ports and chart wiring

The null decision constrains defaults: optional application blocks cannot be placed in the shared map if some supported roles must remove them. Storage backends and schemas remain explicit native configuration in either approach below; no storage translation builder returns.

| Approach | Shared defaults supplied by the chart | Trade-off and failure boundary |
|---|---|---|
| Ports and chart wiring | Shared listener ports, existing mounted-path references, and documented intra-release discovery defaults. Optional caches, storage choices, schemas, and other role-specific application settings remain explicit. | Reduces repeated setup and keeps release/namespace discovery expressions visible, but the chart still maintains a small set of application defaults tied to its topology. Every default needs an audit showing it can be inherited without deletion. |
| Ports only | Shared listener ports are present by default. Users explicitly supply application paths, discovery settings, runtime-file references, storage, and schema in their native map. | Leaves a smaller application-default surface, but complete example configurations and migration checks become more important. A syntactically valid file may still omit discovery or fail to use mounted storage until the user supplies those settings. |

**Author decision, 2026-12-15:** include ports and chart wiring in the shared defaults. The root map contains shared listener ports, existing mounted-path references, and visible intra-release discovery defaults. Storage backends, storage schemas, cache client blocks, and other optional application settings remain explicit native configuration.

Every proposed default must be checked against supported deployment modes and active roles. Discovery expressions may select known service identities and ports from declared topology; they must not evaluate another role's application config or inject hidden application blocks. An optional feature that would require deleting an inherited map must not be populated in the shared defaults.

The ports-only alternative was not selected. The selected policy keeps release- and namespace-aware wiring visible to users while accepting a limited set of chart-maintained application defaults.

### UI target selection: explicit workload control

UI configuration has two separate effects today: the main configuration enables Loki's UI, and the pod arguments select the UI process target on eligible workloads. Gateway routing is a third, separate concern. Moving application values into a native map does not by itself decide who selects the UI target.

| Approach | Mechanism | Trade-off and failure boundary |
|---|---|---|
| Explicit workload control | Keep an explicit chart UI workload control for generated and external roles. It selects eligible UI targets; generated roles must have compatible native UI settings. Gateway routing remains separate. | The target-selection rule is the same for both sources, but users must keep the chart control and native UI setting aligned. Generated mismatches need a clear error; external owners must check their file. |
| Derive generated UI targets from native config | For generated roles, select the UI target from the parsed effective UI setting. External roles use an explicit chart control because their settings are unreadable. Gateway routing remains separate. | Avoids a second UI activation input for generated roles, but makes target selection depend on the chosen source and requires source-aware activation tests. External controls must be clearly documented as external-only. |

**Author decision, 2026-12-15:** use an explicit chart UI workload control for both generated and external roles. It selects the UI target on eligible workloads. It does not inject an application-config override or make the ignored shared map describe an external file.

For eligible generated workloads, the native UI setting must agree with the workload control; report incompatible values before producing manifests. For external workloads, file compatibility is the external owner's responsibility. Gateway UI routing remains a separate control and must select an actual eligible UI backend when a route is produced. The exact moved or retained values paths will be listed in the implementation inventory.

### Public configuration interface

The following is the intended API shape, not a complete installable Loki configuration:

```yaml
config:
  server:
    http_listen_port: 3100
    grpc_listen_port: 9095
  memberlist:
    bind_port: 7946
  # The chart supplies the approved visible wiring defaults here.
  # Supply native storage and schema settings for the deployment.

configStorage:
  kind: ConfigMap
  name: ""  # Use the existing default base name; set a literal name to preserve a custom base.
existingConfig: null

distributor:
  replicas: 3
  config:
    server:
      log_level: debug
  existingConfig: null

querier:
  replicas: 3
  config: {}
  existingConfig: null
```

`configStorage.kind` selects ConfigMap or Secret for generated configuration. `configStorage.name` is generated-object metadata: an empty value selects the existing default base name, and a nonempty literal value supplies the custom base name. It is not another application-config input or a source-selection toggle. An external reference uses an object of this shape:

```yaml
# External-reference API shape; the referenced object must already be managed separately.
existingConfig:
  kind: Secret
  name: loki-main-config
  key: config.yaml
```

External references are metadata, not application-config fragments. Validate the permitted kind, required name, and required key. Project only the selected key to the main `config.yaml` file. Do not require a cluster lookup to render the chart.

Native application maps remain open to Loki fields rather than being limited to a chart-maintained list of all valid Loki settings. Their structural contract requires maps. Used generated maps reject surviving nulls. Wiring-sensitive port fields in used generated configuration additionally require literal integers in the valid TCP/UDP port range, and role values may not diverge from the shared generated ports. Apply these source-dependent checks after source resolution, not through unconditional schema rules that would inspect unused shared application content for an all-external release.

### Source selection

For each active role:

1. Select a non-null component `existingConfig` if present.
2. Otherwise select the non-null global `existingConfig`.
3. Otherwise generate the role's configuration from the shared and component maps.

A null component external reference means inheritance. It is not an opt-out from a global external reference. Empty objects and booleans are not alternate reset syntax. A global external reference therefore excludes generated roles in the initial interface, although individual roles may select different external objects.

When a role resolves to external configuration, reject a nonempty component application-config override. Do not inspect the shared application's content as a description of that external role. The shared map may still be used by other generated roles when there is no global external reference and external objects are selected only for some components.

The old arrangement that generated one base object while mounting a different, externally modified object is not another source mode in this interface. External owners must manage the complete object they supply. Generated and external modes must not recreate that hidden transformation chain.

Within this Loki chart instance, emitted main-config-generator identities and selected external identities must be disjoint by namespace, kind, and name. The data key does not change ownership. Resolve the actual emitted identity set before rendering content and reject overlaps using metadata; do not inspect the cluster. Multiple roles may select the same genuinely external object.

An unused generated base object is not an emitted identity. Complete user objects supplied through the existing extraObjects extension point are not main-config-generator outputs. The check does not prove ownership of parent/sibling objects or objects from a previous release. External owners remain responsible for those boundaries; generated-to-external migration follows the ownership procedure below.

### Generated rendering and object emission

```text
declared deployment mode and component controls
                    |
             active role registry
                    |
       private per-render artifact cache
          /                         \
 external source                generated source
 reference + fixed ports        copied shared/component maps
          |                         |
          |                  recursive role merge
          |                         |
          |                    one tpl pass
          |                         |
          |                parsed YAML map + checks
          |                         |
          |                  final bytes + hash
          \                         /
           object references and pod wiring
```

The active-role registry represents workload-manifest activation, not only positive replica counts. A workload declared at zero replicas can later be scaled by an external controller and must not lack its configuration object. Dedicated ruler readers use the same dedicated-path gate as their workloads. Deployment-mode transitions and zone-aware workloads must also use the shared activation rules.

The cache is initialized within the chart's render context, never as application values. Its role artifacts are not recomputed when a configuration manifest, pod helper, or checksum helper requests them again. Configuration-template request order must not change the result.

After the one template pass, explicitly reject invalid YAML and non-map output. A parsing helper's error-shaped return value must not be accepted as a Loki map. Re-serialization, if used to produce the final file, must not evaluate templates a second time. Define a single final encoding and trailing-newline rule and test the exact mounted bytes, including after Secret decoding.

Configuration objects are emitted once per unique selected generated object identity. Preserve the existing shared generated name and the existing base-name-plus-role convention, and reuse a role identity across that role's zone workloads. A role-specific object must not collide with the shared object or another role's object. The concrete rules and custom-name migration are specified in the implementation inventory. Do not rename StatefulSets, selectors, or PVCs to accommodate this configuration change.

### Template context and supported expressions

All application maps use one documented release-root context. Expressions reading `.Values.config` see the source shared map, not a synthetic view of a merged role. Configuration must not depend on which manifest requested an artifact first, on caller-specific template metadata, or on reading another role's artifact while the cache is being built.

Native booleans and numbers come from YAML. A template substituted into a quoted string is not promised to become a native number or boolean. The shared listener ports must be literal integers even when other configuration strings contain templates.

The interface supports template expressions within map values, not another whole-document structural-template source. A user who requires that generation model may manage a complete external file. Document that templates using random values, the clock, cluster lookup, or mutation are outside deterministic configuration support. A private cache makes consumers agree within one render; it does not make such expressions reproducible across separate renders.

### Port, path, and protocol wiring

One source-aware resolver supplies destination ports for Services, pod ports, gateway upstreams, discovery, routes, and lifecycle annotations. It uses the destination role's selected source and known shared generated ports, not another role's rendered configuration. Retain existing named ports used by probes, monitoring, and namespace policies.

The main file remains `/etc/loki/config/config.yaml`, runtime configuration remains `/etc/loki/runtime-config/runtime-config.yaml`, and data/rule mounts retain their existing identities. A visible generated default can reference a mounted path; an external file receives no injected application reference.

The first replacement release supports the existing plain HTTP/gRPC integrations and standard readiness, build-info, metrics, API, and UI paths. Nonempty HTTP/gRPC listener TLS maps and nonempty server HTTP path prefixes are unsupported for generated roles and receive the explicit contract error listed under Chart-owned arguments. Replacing probes or gateway snippets does not opt into those listener modes. External owners supply files with the same contract; Helm cannot inspect or certify them. Ordinary native client/storage TLS is not prohibited by this listener restriction.

Listener addresses must remain reachable through the pod network. Keep normal wildcard defaults and do not infer reachability of arbitrary literals or environment-expanded addresses. Existing Kubernetes probe overrides remain user-owned settings, not an expansion of supported listener protocols or prefixes. Default probes use the standard unauthenticated endpoints; custom probe behavior is not inferred from application configuration.

### Chart-owned arguments and workload controls

The chart owns main-file selection, environment expansion, target selection, pod-IP memberlist advertisement, and the matching advertised memberlist port. Extra arguments must not replace or contradict those controls. The argument validator must handle the accepted one-dash/two-dash and separated/equal-sign forms rather than checking only one spelling.

The exact reserved transport/control names and generated native-field rules are listed in the Detailed Implementation Plan. Apply them to every retained user argument source, including logline.extraArgs; legitimate chart-generated arguments remain distinct. No remaining “known wiring-sensitive flags” category is delegated to the implementer.

Other supported extra arguments keep their normal command-line precedence and must be disclosed as part of the effective runtime contract. This design does not claim the rendered YAML captures arguments, environment expansion, or mounted external files. Command overrides are supported only when the command accepts the chart's argument and mount contract. Existing CLI-only logline and related feature controls must be migrated deliberately rather than dropped with the old YAML-generation helpers.

### Runtime configuration and other integrations

Reloadable runtime configuration remains separate from main configuration. A runtime-file update must not automatically change the main-config checksum. An external owner who wants runtime overrides must reference the runtime-file path in the external main file. The existing runtime values interface must be inventoried separately from startup aliases before any removed-key validation is defined.

Canary tenant headers and gateway credentials must be explicit canary inputs. Loki's `auth_enabled` field is not an instruction to invent a gateway username or password. Tenant identity, basic credentials, and bearer-token behavior need separate checks using the existing canary facilities where possible. They must behave independently of whether the target Loki config is generated or external.

Gateway authentication and UI routing, enterprise image/license resources, ruler rule files and sidecars, and optional cache services remain chart integrations with their own declared controls. Their application-side references belong in native user-visible configuration when required. Do not silently restore optional application blocks through feature-specific builders.

Remove hidden `useTestSchema` injection. Supply explicit native configuration in test and example fixtures. Leave storage validity and schema semantics to the selected Loki binary and user configuration; use declared deployment mode and component controls to activate workloads.

### Security and credential handling

Configuration exports may contain credentials. Prefer the old chart-rendered mounted file to expanded runtime output, inspect it before sharing, and preserve supported credential references where possible. Never commit or publish an unredacted export.

A ConfigMap does not protect secret content. Generating a Secret does not remove secret material from supplied values, rendered output, release state/history, or authorized Helm access; base64 is not encryption. Environment placeholders require matching pod environment injection and the chart-owned expansion behavior.

External owners manage their objects, access controls, credential updates, and required restarts. This design adds no automatic secret detector or secret-management service and makes no claim that cluster RBAC or encryption was verified. The migration guide must reference this contract instead of repeating different versions of it.

### Validation boundaries

Helm validates configuration-source selection, maps, external-reference shape, active-role parity, supported port constraints, reserved arguments, and generated-byte consistency. Detect removed legacy keys by presence where the coalesced values still contain them, including empty or false values. Do not claim to detect explicit nulls that Helm already erased.

The selected Loki binary validates application semantics with the intended target, environment substitutions, and required mounted files. Those checks do not prove cross-role Kafka compatibility, cluster discovery, storage availability, or safe operational migration. Do not copy Loki's complete dynamic-default or storage-validation implementation into the chart.

For external sources, Helm cannot prove object existence, content validity, or compliance with the file contract during an offline render. The external owner validates these and coordinates restarts after content or credential-source changes.

### Migration and verification requirements

The upgrade guide must identify every removed input, its native-map replacement or separate chart control, and the inputs that remain outside the main-config pipeline. Export every distinct old effective role file and review the old arguments, environment, and mounts before removing legacy values.

Explain that copied discovery names may be fixed to the old release and namespace. Preserve data and resource identity; do not couple the major-version configuration migration to a storage-schema, bucket, retention, or Kafka migration.

The test plan must cover all deployment modes and transitions; active, disabled, null-enabled, and zero-replica workloads; dedicated ruler paths; zone workloads; generated ConfigMaps and Secrets; mixed component external references; key projection; shared port customization; non-divergent role ports; source-aware discovery; explicit false/zero/empty-list merging; rejected surviving nulls; escaped expressions; cache reuse and role isolation; reserved flags; and unchanged workload/PVC identities.

Existing tests establish only the current implementation's behavior. The proposed replacement requires its own tests, supported-Helm coalescing cases, pinned-binary checks, and runtime verification where appropriate. None of those replacement checks should be described as passed merely because the earlier component-config PR was reviewed.

#### Generated-to-external ownership transition

Exporting bytes is not ownership transfer. For a configuration object owned by the old release, use this supported transition:

1. Save the old release values/manifests and identify its owned configuration objects.
2. Export the mounted role files using the credential-handling rules above. Create and verify separately managed copies under different names for objects whose ownership would change.
3. Confirm each copy and selected key exist and satisfy the new external ports, paths, arguments, and UI contract before switching existingConfig.
4. Upgrade using those references, retaining saved old values/content and the external copies through the rollback window. Do not assume an omitted old generated object remains in the cluster.
5. Restore and verify the old release during rollback before removing any external copy that may still be referenced.

The initial guide does not support automatic same-name ownership adoption or keep-annotation transfers. An already independently managed object may retain its name. Objects that remain generated retain the selected naming convention; the distinct-name rule concerns ownership change, not a blanket generated-object rename. Verify this transition and rollback operationally before claiming them supported.

## Alternatives Considered

The choices below distinguish upstream feedback from author decisions. Supporting a breaking replacement does not mean maintainers have approved this design or rejected every other possible implementation.

### 1. Add component overrides above the historical pipeline

**Mechanism:** keep the old templated configuration, structured configuration, convenience values, and storage builders, then merge another component-specific map above their output.

**Argument for it:** a smaller initial change allows existing users to retain their values and introduces role differences without a major migration. This remains an argument when preserving compatibility is more important than simplifying the configuration model.

**Cost:** users and maintainers still need to understand all the existing inputs plus the new role layer. Repeated templating and legacy chart consumers remain part of the design problem.

**Disposition:** maintainer jkroepke requested changes to this approach in [PR #1105](https://github.com/grafana-community/helm-charts/pull/1105). The author accepted designing a breaking replacement. This is the upstream objection that motivates the current draft; it is not evidence of upstream approval of the replacement API.

### 2. Keep old and new configuration systems behind a mode switch

**Mechanism:** select between the historical pipeline and the replacement through an old/new configuration toggle.

**Argument for it:** users can migrate gradually and retain an escape path during the transition. This can reduce the immediate cost of a major ecosystem change.

**Cost:** the chart must retain and test both systems, explain two sets of inputs, and keep their consumers from accidentally reading the wrong values. A temporary switch can become a long-lived compatibility layer.

**Disposition:** rejected by author through approval of the hard replacement direction. The chosen major-version boundary trades an immediate documented migration for one active configuration system. The upgrade guide must address that cost rather than describe the breaking change as effortless.

### 3. Add raw-string and extra-configuration merge inputs

**Mechanism:** provide additional string or override inputs alongside the native map so users can generate arbitrary document structure with Go templates.

**Argument for it:** structural conditions and loops are useful for advanced deployments and can preserve existing string-config workflows.

**Cost:** another merge source reintroduces precedence, evaluation-order, and type questions. A native-map API then no longer describes all the configuration inputs.

**Disposition:** rejected by author through approval of the single shared map and component-map interface. Complete externally managed files remain an alternative for users who need structural generation. The migration guide must identify this loss of in-chart expressiveness rather than imply every old string template can be copied unchanged.

### 4. Fix generated ports to the standard ports

**Mechanism:** require HTTP `3100`, gRPC `9095`, and memberlist `7946` for generated and external configurations alike.

**Argument for it:** one port contract minimizes source-aware discovery and wiring cases. This is the smaller implementation if generated port customization is not required.

**Cost:** it removes shared listener customization even when every generated role can use the same values.

**Disposition:** rejected by author when choosing shared generated-port customization. Fixed standard ports remain approved for external roles. The selected design therefore accepts the implementation and test cost of selecting destination ports according to source type.

### 5. Allow arbitrary component-specific generated ports

**Mechanism:** let every component select its own listener ports, then derive Services and cross-role discovery from each role's effective application configuration.

**Argument for it:** it offers more placement and integration flexibility without requiring common ports across roles.

**Cost:** role configuration rendering can depend on other role configurations, creating ordering problems or cycles. Protocol, TLS, listener-address, and prefix differences make the dependency problem larger than port selection alone.

**Disposition:** not selected by the author; the approved policy allows only shared generated ports and fixed external ports. The source-aware resolver is intentionally limited to known port inputs rather than arbitrary application-config inference.

### 6. Guarantee null deletion through all values sources

**Mechanism:** interpret a component null as removal of an inherited shared key and promise that a supplied null always reaches that merge operation.

**Argument for it:** selective deletion makes a shared base easier to reuse when a role must omit a setting entirely.

**Cost:** Helm processes chart defaults and user values before the chart's role merge. Some nulls can disappear there. Reconstructing discarded values is not a chart helper's responsibility, and guaranteeing every input path would add toolchain and upgrade constraints.

**Disposition:** rejected by author after the scratch experiment and clarification. The chart leaves Helm's native values handling intact and rejects only application-map nulls that remain visible to its own merge. Optional role-only blocks belong in component maps. This choice loses convenient deletion, so supported fixtures must demonstrate that the remaining defaults do not require it.

### 7. Pass rendered role results explicitly between helpers

**Mechanism:** compute each role's final configuration once in a workload entry point and pass the resulting data to all helpers that emit objects, mounts, and checksums.

**Argument for it:** the data flow is visible and does not require a shared mutable cache. This can be preferable when workload rendering is already being centralized.

**Cost:** every relevant workload entry point and helper call must be adapted, including zone loops and dedicated-role wrappers. Missed callers cannot be allowed to fall back to a second renderer.

**Disposition:** rejected by author when selecting and later reaffirming a private per-render cache. The cache retains separation between the existing manifest templates but must pay its own isolation and lifecycle testing cost.

### 8. Re-render with a pure deterministic helper instead of caching

**Mechanism:** let object and pod templates call the same copied-input renderer independently, with stable context and supported deterministic expressions.

**Argument for it:** no cache lifecycle is required. This can satisfy byte equality without exactly one evaluation and remains a viable correctness approach under the stated expression contract.

**Cost:** computation repeats and unsupported nondeterministic expressions have no agreement guarantee.

**Disposition:** the author retained cached reuse to avoid threading a rendered artifact through the existing object/workload helper boundaries, accepting its lifecycle and test cost. This does not establish that deterministic re-rendering is incorrect or slower in a measured workload. Exactly one construction is the selected cache's internal invariant, not an independent end-user feature.

### 9. Supply only listener ports as shared defaults

**Mechanism:** provide shared port numbers but require users to configure all mounted-file paths, runtime references, and discovery addresses explicitly.

**Argument for it:** this minimizes chart-maintained application defaults and leaves more of the configuration under the user's direct control.

**Cost:** more setup is repeated, and a file can pass syntax checks while failing to use mounted data or discover chart-managed services. Exported literal service names can also reduce release and namespace portability.

**Disposition:** rejected by author when choosing ports and chart-wiring defaults. The selected defaults must remain visible and limited to entries that can be inherited without deleting optional application branches.

### 10. Discover external configuration through cluster lookup

**Mechanism:** fetch an external ConfigMap or Secret while rendering and inspect its application settings to derive ports and other behavior.

**Argument for it:** when access exists, the chart could inspect more information than an object reference alone provides.

**Cost:** rendering depends on cluster access, namespace permissions, object existence, and when that object is updated. Offline renders and newly provisioned objects no longer have the same behavior. Reading a file also cannot prove its runtime compatibility after environment substitution and command-line overrides.

**Disposition:** rejected by author through approval of the fixed external integration boundary. External owners supply a complete compatible file and coordinate content-change restarts. No mandatory lookup or external-content merge is part of this design.

### 11. Preserve custom listener TLS and prefixes through manual integration overrides

**Mechanism:** permit custom listener protocols or HTTP prefixes when users also replace probes, gateway upstreams, and route behavior.

**Argument for it:** deployments that already manage those integrations could retain more flexibility within the chart.

**Cost:** the supported override combinations and their application assumptions substantially expand the first replacement's wiring and validation surface, especially when some files are externally managed.

**Disposition:** rejected by author for the first release when choosing standard protocols and paths. This does not prohibit unrelated object-store/client TLS, but a replacement probe does not opt a Loki HTTP/gRPC listener into unsupported protocol or prefix behavior.

### 12. Require a second native value for the advertised memberlist port

**Mechanism:** expose literal native bind and advertised ports and require users to keep their values equal when choosing a shared custom memberlist port.

**Argument for it:** the native file would remain authoritative for both settings, with no additional command-line override.

**Cost:** one logical endpoint requires repeated numbers and a failed deployment when a user updates only the listener while the advertised port keeps its separate default.

**Disposition:** rejected by author when choosing the chart-owned advertised-port argument. The advertisement is derived from the role's known port, and this CLI ownership is documented alongside the existing pod-IP advertisement.

### 13. Change generated configuration names to release-scoped defaults

**Mechanism:** replace the old shared base name with a release-scoped name and derive role names from it, avoiding the current default's cross-release collision risk.

**Argument for it:** it would make the default names safer when multiple releases share a namespace.

**Cost:** outside references to existing generated ConfigMaps or Secrets would change even when the deployment's application configuration and data identities are retained.

**Disposition:** rejected by author when resolving the draft's naming inconsistency. Keep the existing shared and base-plus-role names. Provide one generated base-name metadata field to carry a resolved custom name forward, and document collision risks instead of silently renaming objects.

## Detailed Implementation Plan

This plan targets the published component-config branch, `opencode/loki-component-config`, as the replacement's starting point. Numbered sections describe change areas; execute them through the checkpoints below, not by removing old inputs before their consumers are ready. The existing unpublished Kafka-ingester and Kafka-example branches are downstream consumers, not implementation inputs for this PR. Design documents in the repository root are private drafting artifacts and are not part of the one-chart code-change list below.

### 1. Establish the baseline and change boundary

Implementation requires a separate request; this accepted document does not itself start coding. Recheck the upstream chart major before choosing the release number; with a 22.x target, use 23.0.0 and the corresponding Upgrading heading. Do not update the Loki image, rollout-operator dependency, storage format, schema history, buckets, or retention as part of this change.

**Author decision, 2026-12-16:** amend unpublished commits when a change belongs with their existing intent; add follow-up commits to reviewed PR #1105. Do not amend or force-push its reviewed history. After changing the base, rebase the unpublished dependent branches while preserving their separate scopes. Preserve those child branches until their adaptation is requested. Do not publish implementation updates or reviewer replies as part of drafting.

The excluded `charts/loki/hack/test_kafka_ingestion_render.py` stays excluded. No replacement Helm-version test harness, Python null-coalescing runner, or CI hook for that runner is part of this plan. Use the existing Helm test workflow and focused contract fixtures.

#### Stable checkpoints and atomic cutover

| Checkpoint | Change boundary and active behavior | Required checks |
|---|---|---|
| A: inactive preparation | Add private helper definitions, explicit native test data, and helper tests through test-local contexts. Old public values and renderer remain active. No new user API or compatibility toggle. | Existing tests/lint pass; added helper checks pass; existing default rendered behavior unchanged. |
| B: atomic replacement | Switch defaults/schema, renderer/emitter/mounts, all wired consumers, argument validation, mode/count rules, legacy diagnostics, native CI/test fixtures/assertions, and minimum API/upgrade docs together. Remove the old active pipeline. | Reproducible schema; full tests; complete CI/example lint/render; source/ownership/type/flag/port/replica checks pass. No partially converted public consumer. |
| C: operational acceptance | Complete operator examples/runbook and required source-transition/runtime evidence. Fix verified defects within their intended scope. | Extra dependency-context fixture check below; intended binary validation; required staging gates before compatibility claims. No unperformed runtime test marked passed. |

Internal inactive preparation is not another supported configuration source. A stable checkpoint cannot be a partially switched chart. PR #1105 retains follow-up review commits; unpublished coherent local fixes may be amended before publication.

Checkpoint A is limited to the new private helper definitions, explicit fixture data, and helper tests that can use synthetic test-local contexts without exposing the new public values. Its exact initial file group is templates/_config.tpl, templates/_components.tpl, ci/fixtures/native-filesystem.yaml, ci/fixtures/native-s3.yaml, and tests/component-config/merge_test.yaml. Full cache-driver and parent-fixture activation waits for Checkpoint B, when the public input/schema cutover is coherent. The actual parent dependency-context fixture need not be activated until the new API exists. Its source files can be prepared without becoming a public runtime mode.

Checkpoint B is the atomic group containing values/schema, emitters, mounts, routing/discovery consumers, validation, replica rules, converted fixtures/assertions, and the minimum public API/upgrade documentation. Checkpoint C supplies the additional operational evidence and completed runbook before publication is requested. Every checkpoint must remain renderable and testable; no public old/new toggle is introduced.

### 2. Freeze the concrete input contract

- `config` is the shared native application map. `configStorage.kind` is the generated-object kind, restricted to ConfigMap or Secret. `configStorage.name` is an optional literal generated base name; empty uses the existing default. These are object metadata, not another application-config layer.
- Every Loki role in the registry below has `config` and nullable `existingConfig`. An absent role map inherits; a map is merged; a surviving null inside an application map receives a path error. The null inheritance rule for an external reference is separate.
- External references have literal `kind`, `name`, and `key` metadata. Non-null references require all three fields. Empty maps and false are errors, not reset syntax. A component reference overrides the global reference, and a null component reference inherits it.
- Add explicit root `ui.enabled` for workload target selection. Move UI proxy selection to `gateway.ui.enabled`, retaining the existing requirement that an eligible UI backend exists before a UI route is produced. For an eligible generated role, native `ui.enabled` must agree with the workload control. An external owner supplies that agreement in its file.
- Move gateway-owned tenant input from `loki.tenants` to `gateway.tenants`, retaining its existing tenant-list shape and gateway auth/admin behavior. This is not native Loki application configuration.
- Keep canary tenant identity at `lokiCanary.tenant.name`. Add `lokiCanary.basicAuth.username` and `lokiCanary.basicAuth.password` with empty defaults; both are required together to send basic credentials. They cannot be combined with an enabled bearer-token source. Retain the existing bearer-token mechanism. Emit tenant identity when explicitly configured, independently of native Loki `auth_enabled`. Remove the old tenant-password and monitoring-tenant fallback paths with migration errors when observable.
- Retain `loki.runtimeConfig` as the separate reloadable-file interface in this change. It is not a startup alias and must not be rejected with removed startup keys. Preserve its object identity, content key, and mount path; do not add runtime bytes to the main-config checksum.
- Move CLI-only logline feature controls from `loki.logline` to root `logline`, preserving their shape and argument semantics. Preserve unrelated image, security, resources, environment, and scheduling interfaces under their existing keys.

The explicit field moves above must appear in the migration map. There is no parallel old/new compatibility path. Schema annotations must not cause retired fields to disappear into defaults: remove their defaults, and allow the migration validator to report retained legacy keys by presence rather than silently consuming them.

The removed-input inventory for this branch is:

| Old input | New input or migration requirement |
|---|---|
| `loki.config`, `loki.structuredConfig` | Export the old effective map into root `config`; place role differences in component `config`. No raw string source remains. |
| `loki.analytics`, `loki.auth_enabled`, `loki.block_builder`, `loki.bloom_build`, `loki.bloom_gateway`, `loki.compactor`, `loki.compactor_grpc_client`, `loki.distributor`, `loki.frontend`, `loki.frontend_worker`, `loki.index_gateway`, `loki.ingester`, `loki.ingester_client`, `loki.limits_config`, `loki.operational_config`, `loki.pattern_ingester`, `loki.querier`, `loki.query_range`, `loki.query_scheduler`, `loki.server`, `loki.storage_config`, `loki.tracing` | Move each native subtree to the same key under root `config`, or its intended component map. |
| `loki.commonConfig`, `loki.schemaConfig`, `loki.rulerConfig` | Use native `config.common`, `config.schema_config`, and `config.ruler`, or the corresponding role map. |
| `loki.memberlistConfig`, `loki.extraMemberlistConfig` | Supply one native `config.memberlist` map rather than a special full/extra-memberlist precedence path. |
| `loki.storage` | Export its rendered native `common.storage` and `storage_config` content. Preserve native named stores, bucket lists, and schema references; do not invent a new backend translation. |
| `loki.testSchemaConfig`, `loki.useTestSchema` | Supply explicit native schema/storage in user values or the complete test fixtures. |
| `loki.configStorageType` | Use `configStorage.kind`. |
| Matching old `loki.generatedConfigObjectName` and `loki.configObjectName` | Keep the generated source; copy any nondefault resolved base name to `configStorage.name`. Empty new `configStorage.name` means the existing default, not disabled generation. |
| An external old `loki.configObjectName` | Use the corresponding complete `existingConfig` reference with its kind, resolved name, and data key. |
| Old generated and mounted names that select different contents | Choose a complete external object; the old generate-then-transform mode is not retained as a second source pipeline. |
| Component `structuredConfig` fields | Use the same role's `config` map. |
| `loki.ui` | Separate native application UI settings under `config.ui`, workload selection under `ui.enabled`, and proxy control under `gateway.ui.enabled`. |
| `loki.tenants`, `loki.logline` | Move chart-owned gateway tenant settings to `gateway.tenants`, and CLI-only logline controls to root `logline`. |
| `lokiCanary.tenant.password`, old monitoring tenant fallbacks | Use explicit canary tenant/basic-credential inputs. Review whether basic authentication is actually wanted instead of automatically copying a password into an unrelated auth mode. |

Additional removed root-level builder inputs:

| Old input | Native migration requirement |
|---|---|
| migrate.fromDistributed.enabled / migrate.fromDistributed.memberlistService | When previously enabled, include the old reachable seed explicitly in the complete config.memberlist.join_members list alongside the intended new seed. When false, do not invent an old seed. |
| tableManager.retention_deletes_enabled | Preserve the rendered value in native table_manager.retention_deletes_enabled in shared or table-manager role config. |
| tableManager.retention_period | Preserve the rendered native value/duration in table_manager.retention_period without reinterpreting units. |

Remove these old defaults and builder branches. Reject observable retained keys, including false and zero. Root migrate may be rejected first by the closed root schema; document that error and its native replacement rather than introducing a fake default solely to force a template error. Nested aliases that reach the migration checker receive the precise old path and replacement. Helm-erased nulls remain undetectable.

Do not remove tableManager.enabled, declared deployment-mode transitions, or ingester zone-migration controls: they are distinct workload interfaces. Migration tests must preserve the full intended seed list despite list replacement and preserve retention values without changing policy.

Retain other Kubernetes-facing `loki` fields and `loki.runtimeConfig`. Keep the existing open nested metadata schema behavior needed for path-specific legacy diagnostics; do not add old application defaults merely to make their field names visible to the generator. Unknown root keys remain constrained by the chart schema, while native application maps remain open.

### 3. Supply only the selected visible wiring defaults

Populate the shared native map with literal standard HTTP/gRPC/memberlist listener ports, `common.path_prefix: /var/loki`, the runtime-file reference, memberlist join discovery, and the topology-aware common compactor address where applicable. Discovery values are visible string expressions using declared role/source metadata; they do not render another role's configuration.

Do not prepopulate storage backends, schemas, cache-client branches, optional bloom/dataobj settings, or other feature blocks that some roles would need to delete. Frontend/scheduler/index-gateway clients and dedicated ruler application settings that are optional must be shown explicitly in the corresponding complete fixtures/examples, with pure address helpers where useful, rather than restored through hidden builders. Enabling dedicated ruler workloads does not justify a second hidden YAML merger: generated native evaluation settings must explicitly match the selected topology, and external owners must supply their equivalent.

CI install values must be complete for their scenario. Unit tests can load explicit fixture files using helm-unittest's normal values mechanism; Helm install values files must not acquire a made-up include convention. Preserve every existing CI storage backend and schema history while translating its syntax.

### 4. Register roles once and preserve workload identity

A role descriptor records the existing values key, stable role ID, Loki target, supported mode predicate, enabled-value rule, dedicated-path condition if any, memberlist membership, and UI eligibility. Register every current Loki process role listed in the workload file rows below. The monolithic role maps `singleBinary` to `single-binary` and target `all`. Dedicated ruler frontend/scheduler roles keep their underlying query targets. Table-manager retains its existing explicit activation rule.

Activation means the workload manifest should exist, even at zero replicas. Preserve the existing boolean-or-default-true rule for components whose enabled key is optional; do not accidentally interpret null differently in objects and workloads. Preserve opt-in false defaults where they already exist. Keep current deployment-mode names and transition aliases. Replace storage-derived mode activation with explicit topology; do not implement a partial native storage parser.

Use the same canonical predicates in the main-config emitter and workload entry points. Keep names, selectors, PVC templates, claims, StatefulSet policies, recreate jobs, and lifecycle semantics unchanged unless the configuration mount itself needs to change. A role with zone workloads has one artifact and one role configuration identity, not one independently evaluated map per zone.

#### Monolithic replica contract

The new literal chart default is one. Do not re-inject that default from a helper when Helm has already removed the key.

| Condition | Manifest behavior |
|---|---|
| Role inactive/disabled | No monolithic workload; its default does not create a mode conflict. |
| User omitted count; chart default retained | `spec.replicas: 1` |
| Explicit zero, no controller | `spec.replicas: 0`; config and declared workload still exist. |
| Positive integer N, no controller | Emit N without the Loki-storage clamp. |
| Missing after coalescing or null | Omit `spec.replicas`; Kubernetes/controller defaulting still applies. |
| Existing supported HPA or KEDA enabled | Omit workload count; retain its controller min/max semantics. |
| Both HPA and KEDA enabled | Keep the existing mutual-exclusion error. |
| Negative or noninteger count | Reject; null remains the supported omission case. |

Keep Kubernetes PVC/kind restrictions. Remove only storage-derived count logic. Normalize old values against the old emitted/live desired count before upgrade: an old explicit zero or ignored positive value is not evidence of the actual old pod count. Native storage suitability is not certified by this table.

Set the actual chart default to `singleBinary.replicas: 1` and remove the old Loki-storage-dependent monolithic count helper and associated checks. Keep Kubernetes persistence/kind restrictions. Validate mode conflicts using active descriptors, not inactive roles' raw defaults; otherwise the new default of one would incorrectly conflict with Distributed mode.

Before upgrade, compare the old emitted/live controller-managed count with the intended new count. Old explicit zero or ignored positive values must not be copied blindly: zero now means zero without a controller. Retaining one pod means taking the new default or explicitly setting one. Keep the supported HPA/KEDA omission and mutual-exclusion behavior. Storage suitability remains a binary/runtime responsibility.

#### Configuration role ID versus executable target

The configuration-role ID is the object suffix and cache role key. Never derive it from an executable target or a target list containing UI. Existing per-role names are preserved for the five emitted cases in the reviewed branch; other roles gain newly supported role objects under the same naming rule.

Use `configRoleId` for the role suffix/cache role key. Executable target below is the base process target before optional UI modules; it never supplies an object-name suffix.

| Values key | configRoleId / suffix | Executable target | Existing role object emitted by reviewed branch? |
|---|---|---|---|
| `singleBinary` | `single-binary` | `all` | No — new role-config support |
| `read` | `read` | `read` | No — new role-config support |
| `write` | `write` | `write` | No — new role-config support |
| `backend` | `backend` | `backend` | No — new role-config support |
| `ingester` | `ingester` | `ingester` | Yes |
| `distributor` | `distributor` | `distributor` | Yes |
| `querier` | `querier` | `querier` | Yes |
| `queryFrontend` | `query-frontend` | `query-frontend` | No — new role-config support |
| `queryScheduler` | `query-scheduler` | `query-scheduler` | No — new role-config support |
| `indexGateway` | `index-gateway` | `index-gateway` | No — new role-config support |
| `compactor` | `compactor` | `compactor` | No — new role-config support |
| `ruler` | `ruler` | `ruler` | Yes |
| `rulerQuerier` | `ruler-querier` | `querier` | Yes |
| `rulerQueryFrontend` | `ruler-query-frontend` | `query-frontend` | No — new role-config support |
| `rulerQueryScheduler` | `ruler-query-scheduler` | `query-scheduler` | No — new role-config support |
| `bloomBuilder` | `bloom-builder` | `bloom-builder` | No — new role-config support |
| `bloomGateway` | `bloom-gateway` | `bloom-gateway` | No — new role-config support |
| `bloomPlanner` | `bloom-planner` | `bloom-planner` | No — new role-config support |
| `patternIngester` | `pattern-ingester` | `pattern-ingester` | No — new role-config support |
| `dataobjBuilder` | `dataobj-builder` | `dataobj-builder` | No — new role-config support |
| `dataobjCompactionPlanner` | `dataobj-compaction-planner` | `dataobj-compaction-planner` | No — new role-config support |
| `dataobjCompactionWorker` | `dataobj-compaction-worker` | `dataobj-compaction-worker` | No — new role-config support |
| `loglineIndexBuilder` | `logline-index-builder` | `logline-index-builder` | No — new role-config support |
| `loglineScheduler` | `logline-scheduler` | `logline-scheduler` | No — new role-config support |
| `loglineCompactor` | `logline-compactor` | `logline-compactor` | No — new role-config support |
| `overridesExporter` | `overrides-exporter` | `overrides-exporter` | No — new role-config support |
| `tableManager` | `table-manager` | `table-manager` | No — new role-config support |

The shared object keeps its agreed base name. Custom resolved bases use `configStorage.name`. Do not truncate, hash, or rename existing identities to implement this table; retain the invalid/overlong-name error policy.

### 5. Build the private cache in two stages

First initialize immutable role/source/port metadata for all active roles. This stage reads declared topology and source references, then selects fixed constants for external roles. Read and validate shared literal application ports only if a generated role needs them; do not inspect otherwise unused shared application values in an all-external release. This stage does not evaluate application templates. Discovery helpers can use the resulting metadata without requesting another role's content.

Then resolve generated role content on demand. Cache entries have explicit building/ready state; re-entering a building role is an error. Cache state lives in a private chart-instance root-context map, not in `.Values` and not in a global persistent store. The context must be new for every render and isolated from dependency-chart instances. Roles with empty overrides reuse one saved shared-content artifact, not independently evaluated copies with the same object name. A duplicate generated identity with different final bytes is an error, never an instruction to choose one result silently.

A generated artifact contains the selected object identity, the final UTF-8 file bytes, its SHA-256 checksum, and the already-resolved wiring metadata. An external artifact contains only the validated reference and fixed external wiring metadata; it has no generated bytes or content checksum.

Copy merge inputs. Merge map/map pairs recursively and otherwise replace with the role value, including false, zero, empty strings and empty lists. Walk maps and lists for surviving nulls and report a role-qualified path. Serialize the merged input, run one template evaluation in a normalized release-root context, require a valid YAML map, apply the chart-contract checks, then serialize the final map with LF line endings and one final newline. Do not run tpl after parsing. Native scalar types are not inferred from quoted interpolation output.

Normalize the template metadata so it cannot depend on the first requesting file: use the chart's stable template base path and canonical main-config template identity. `.Values.config` remains the source input. Private cache content is not another supported input available for application templates. Preserve standard release/chart/files/capability context required by documented expressions.

The normal renderer may use deep-copy plus overwrite merge only if focused tests prove the selected empty-value behavior on the normal supported toolchain. A Helm 3.22.1 scratch check preserved false, zero, an empty string/list, recursive siblings, and the original base map. That observation is not a claim about every toolchain; the contract tests remain authoritative. No dependency or custom Helm plugin is introduced for merging.

Do not add a regex-based function blacklist or claim the chart removes functions from Helm's tpl engine. Supported deployment expressions must be pure and deterministic. The private cache enforces reuse of a computed result within one render; it does not certify the behavior of arbitrary user-supplied template code across renders.

For cache-reuse tests, use a test-only sentinel that would differ if evaluated twice and assert reuse across object and pod callers in either order. Such instrumentation is not a supported nondeterministic production expression. Do not add runtime debug inputs or mutate application values merely to expose a test counter.

#### Internal helper contracts

- loki.config.emit is the normal named emitter used by config.yaml and the test driver.
- loki.config.artifact takes a dictionary containing ctx and roleId, ensures the role is ready, and returns an immutable serialized record. Its fields are source, reference (namespace/kind/name/key), ports (http/grpc/memberlist), and generated-only fileBytes/checksum. External records omit generated bytes/checksums.
- Callers use the same record; test drivers independently decode actual emitted object bytes instead of comparing two copies of a cached checksum.



#### Main-chart driver cases

Use `tests/component-config/cache_test.yaml`. Select only production `templates/extra-manifests.yaml` for the driver cases; underscore helper definitions remain available. The existing facility accepts multiline string objects and evaluates them with `tpl`.

The test-local driver constructs a fresh root using standard context fields, without a private cache. Define these normal internal production helpers in the planned `_config.tpl`, not as public debug values:

- `loki.config.emit`: normal object emitter used by production `config.yaml` and the driver.
- `loki.config.artifact`, taking `{ctx, roleId}`: ensure the role is ready and return its immutable serialized artifact with source/reference/ports and generated bytes/checksum where applicable.

Use this explicit internal result shape: `source` (`generated` or `external`), `reference` (`namespace`, `kind`, `name`, `key`), `ports` (`http`, `grpc`, `memberlist`), and—for generated content only—`fileBytes` and `checksum`. The emitter and pod helper use this same record. The driver independently obtains actual emitted bytes from the object rather than comparing two copies of the artifact's own checksum.

The driver calls the emitter and existing `loki.podTemplate` in a selected order using that same root, decodes the generated object, base64-decodes a Secret if needed, parses the pod result, and emits comparison fields that the YAML suite asserts.

Cases must cover:

1. Object first and pod first, each with exact decoded-byte/hash/reference agreement.
2. Repeated ready-artifact requests and shared empty-override identities.
3. A test-only random sentinel in a valid string-valued config field so repeated content evaluation would change the bytes. It is not supported production nondeterminism.
4. A test-local recursive call to the currently building role, with a role-qualified error assertion.
5. Separate root dictionaries, including equal role/chart identifiers with different native input, plus before/after checks that application Values were not used as the cache.
6. Representative storage-kind, zone, and dedicated-role references without a second renderer.

#### Actual dependency-context fixture

The following five test-only paths are part of the accepted allowlist:

| Action | Path | Purpose |
|---|---|---|
| Create | `charts/loki/ci/fixtures/config-cache-contexts/Chart.yaml` | Parent with two local Loki dependencies, aliases `left` and `right`, via `file://../../..`. |
| Create | `charts/loki/ci/fixtures/config-cache-contexts/values.yaml` | Complete native monolithic test input with distinguishable valid string markers. |
| Create | `charts/loki/ci/fixtures/config-cache-contexts/templates/context-probe.yaml` | Invoke normal helpers with actual `.Subcharts.left` and `.Subcharts.right` contexts and report isolation/unchanged-value checks. |
| Create | `charts/loki/ci/fixtures/config-cache-contexts/tests/context_test.yaml` | Assert correct child content/reference under both request orders. |
| Create | `charts/loki/ci/fixtures/config-cache-contexts/.gitignore` | Exclude generated fixture `charts/` and `Chart.lock`. |

Use the exact local source version rather than an unrelated published chart. The chart's existing `ci/` ignore rule must prevent recursively packaging the fixture in its own Loki child dependency. Test-only driver contexts supply fixed canonical template metadata when a helper-only context lacks caller metadata; no production context behavior is changed for testing.

Required checkpoint commands use existing tooling:

```sh
helm dependency build charts/loki
helm dependency build charts/loki/ci/fixtures/config-cache-contexts
make helm-unittest HELM_CHART=loki
make helm-unittest HELM_CHART=loki/ci/fixtures/config-cache-contexts
```

The nested-fixture command is a separately recorded required check, not automatically discovered by current main-chart CI. This proposal leaves the CI script and excluded Python runner unchanged. Automatic CI enforcement of the extra command requires a separately approved CI edit.

#### Test-mechanism evidence and limits

Five scratch-only tests passed on `helmunittest/helm-unittest:4.2.0-1.1.0`: three through the existing extraObjects path for caller order/root isolation, and two with actual sibling Helm dependency contexts. Those prototypes use small probe helpers—not the future Loki renderer.

- ExtraObjects prototype/results: `/private/var/folders/gd/rbnlxh4d7jz721_l4mbbbqvc0000gp/T/opencode/loki-resolution-harness-4zt86vus/`
- Sibling-context prototype/results: `/private/var/folders/gd/rbnlxh4d7jz721_l4mbbbqvc0000gp/T/opencode/loki-alias-harness-dixegn9o/`

This establishes a feasible driver mechanism only. Production helper integration, recursion, full alias fixture behavior, Loki validity, and runtime behavior remain unverified. No prototype files were added to the repository.

### 6. Emit objects and mount exactly the hashed file

Keep one emitter, `templates/config.yaml`, and delete the separate component-config emission file. Emit generated identities in a stable order after resolving the required active artifacts. Deduplicate an identity shared by generated roles with empty overrides. A nonempty role override receives its role identity even if its current bytes happen to equal the shared bytes; names must not depend on a content hash that changes every edit.

**Author decision, 2026-12-15:** preserve existing generated configuration names. Resolve the generated base name from nonempty literal `configStorage.name`, or use the existing `loki.name` helper when that metadata value is empty. The shared generated object uses that base name. A role-specific object uses the same base name followed by `-` and its configuration-role ID from the authoritative mapping above, preserving the convention in the reviewed branch. Zone workloads reuse that role name.

Do not add a release prefix, content hash, truncation suffix, or automatic renaming step. Validate each final object name and report an invalid or overlong derived name instead of changing it. When migrating an old templated custom base name, copy its current resolved name into `configStorage.name`; the guide must explain that a captured literal can reduce portability to other releases. No separate generated-name and mounted-name fields or hidden postprocessing source return.

This preserves the existing default's collision risk when multiple releases choose the same generated base in one namespace. Document that risk and require users to choose distinct explicit base names where needed; do not claim the chart can detect other releases during an offline render. External references continue using the names supplied by their owners. Workload names, selectors, and PVC identities remain unchanged.

For generated ConfigMaps, the decoded data value must equal the cached bytes. For generated Secrets, base64-decode to those same bytes. Hash that cached file, not the object YAML, labels, metadata, or a second template evaluation. For external ConfigMaps and Secrets, project the selected key to `config.yaml`; no lookup or synthetic content checksum is added. An external reference change still changes the pod specification naturally, but an in-place external-content update is the owner's restart responsibility.

Before emitting configuration content, compare the actual generated identity set with selected external references for this chart instance. Reject equal namespace/kind/name tuples regardless of key. Permit external/external sharing and distinguish user-supplied complete extraObjects from main-generator outputs. Do not claim this offline check discovers previous-release or other chart ownership; use the migration procedure for those transitions.

### 7. Apply the selected port, advertisement, and protocol rules

Resolve each destination role's HTTP/gRPC/memberlist ports from its source metadata. Generated roles use the shared literals; external roles use 3100/9095/7946. Reject component divergence, noninteger or out-of-range ports, and port expressions whose runtime value Kubernetes cannot know. Keep existing named container/Service ports so monitoring and namespace policies continue to work.

**Author decision:** the advertised memberlist port is a chart-owned argument, alongside the existing pod-IP advertised address. Derive it from the role's known memberlist port and reserve it against extra-argument replacement. Do not silently rewrite the user's map. If generated native advertised-port input is present, reject a conflicting value and explain that the chart owns advertisement. External owners accept the same argument contract.

Keep the existing memberlist headless Service identity and named target. Generated bootstrap defaults must use supported DNS-SRV discovery of that named port so mixed endpoint ports are not reduced to an address list with one assumed port. Loki v3.7.11 source supports the required DNS service-discovery format; Kubernetes SRV answers and joining with mixed ports remain a required integration gate. If that gate fails, stop and return to design review instead of silently restricting the approved source policy or inventing new seed services.

Keep the existing Service port name `tcp` and target name `http-memberlist`. Its advertised Service port uses the shared generated bind port when an active generated memberlist role exists, otherwise the external constant. The generated SRV seed refers to that named Service port, and endpoint resolution must retain each pod's actual named target port. Do not add a second seed-Service topology as an unreviewed fallback.

**Author decision:** the first release supports standard plain HTTP/gRPC listeners and the existing readiness, build-info, metrics, API, and UI paths. Reject incompatible explicit generated server TLS blocks, custom nonempty HTTP path prefixes, and reserved CLI forms that change that contract. Do not block unrelated storage-client TLS or other native application encryption settings merely because they contain TLS keys. Listener reachability and client compatibility still require runtime validation. External owners supply a compatible file; replacing a probe does not opt into unsupported listener protocols.

### 8. Make chart-owned arguments explicit

Keep chart-generated arguments separate from all four user lists until validation: global.extraArgs, defaults.extraArgs, active component extraArgs, and logline.extraArgs where used. Do not mark a workload-specific list containing logline user extras as trusted. Normalize one/two leading dashes and the name before the first equals sign. Reject the reserved names below with assigned or separated values. Do not substring-match opaque values.

Reject dynamic names or whole tokens that become flags after environment expansion; use a literal flag name and assignment-form environment-expanded value instead. Keep ordinary unreserved ordering and precedence. Chart-generated operational arguments are not all silently reserved by this contract; preserve their documented behavior outside the fixed set.

This is a literal reserved-name policy for the selected baseline. Supporting another binary requires auditing its aliases; this is not a claim about every arbitrary custom image. Normalize the flag token before its first `=`. Do not substring-match values or validate a final mixed workload list as though every entry was chart-generated.

| Reserved name | Contract |
|---|---|
| `config.file` | Chart-selected mounted file |
| `config.expand-env` | Chart-selected environment expansion |
| `target` | Chart-selected process modules |
| `legacy-read-mode` | Declared workload/module topology |
| `memberlist.advertise-addr` | Chart-selected pod-IP advertisement |
| `memberlist.advertise-port` | Chart-selected source-aware advertised port |
| `server.http-listen-port` | Shared/fixed HTTP wiring |
| `server.grpc-listen-port` | Shared/fixed gRPC wiring |
| `server.http-listen-network` | Supported listener network |
| `server.grpc-listen-network` | Supported listener network |
| `server.http-listen-address` | Listener changes belong in visible native config |
| `server.grpc-listen-address` | Listener changes belong in visible native config |
| `memberlist.bind-port` | Shared/fixed gossip wiring |
| `memberlist.bind-addr` | Listener changes belong in visible native config |
| `server.path-prefix` | Standard HTTP path contract |
| `server.http-tls-cert-path` | No listener TLS integration in this release |
| `server.http-tls-key-path` | No listener TLS integration in this release |
| `server.http-tls-client-auth` | No listener TLS integration in this release |
| `server.http-tls-ca-path` | No listener TLS integration in this release |
| `server.grpc-tls-cert-path` | No listener TLS integration in this release |
| `server.grpc-tls-key-path` | No listener TLS integration in this release |
| `server.grpc-tls-client-auth` | No listener TLS integration in this release |
| `server.grpc-tls-ca-path` | No listener TLS integration in this release |

The chart's own generated arguments using these names are trusted inputs. Identical names in any of the four user lists fail. Other existing operational arguments keep their documented precedence; this is not a blanket ban on `server.*`, client TLS, or every argument that happens to be generated today.

Apply native-field checks only after source resolution and only to used generated inputs/effective maps. An all-external release does not validate ignored shared app content as though it described its files.

| Native field | Proposed acceptance |
|---|---|
| `target`, `legacy_read_target` | Reject presence in used generated config; module/topology selection is chart-owned. |
| `server.http_listen_port`, `server.grpc_listen_port`, `memberlist.bind_port` | Shared literal integers 1–65535. A role omits or repeats them; no divergence or expression-generated port. |
| `memberlist.advertise_port` | Optional literal may repeat the known role port. Reject conflict; the CLI owns runtime advertisement. |
| `memberlist.advertise_addr` | The chart pod-IP argument overrides it. Document that the native value is not authoritative; do not rewrite the map. |
| `server.http_listen_network`, `server.grpc_listen_network` | Omitted or TCP network `tcp`, `tcp4`, or `tcp6`. IP-family reachability remains a runtime obligation. |
| `server.http_listen_address`, `server.grpc_listen_address`, `memberlist.bind_addr` | Keep native types/defaults. They must be pod-network reachable; no automatic host rewrite or claim that Helm resolves runtime addresses. |
| `server.http_tls_config`, `server.grpc_tls_config` | Omitted or an empty map. No nonempty listener TLS map. |
| `server.http_path_prefix` | Omitted or empty string. No custom prefix or undocumented normalization. |

These are chart wiring checks, not the complete Loki schema. Other native settings still require the intended binary and runtime checks. Diagnostics name the role/input path rather than dumping configuration contents.

### 9. Replace consumers and migrate tests together

The table below is the complete intended file-change list for the selected branch snapshot. Rows for tests require both values migration and any changed output assertions; they are not permission to erase existing coverage. Root drafting artifacts, the excluded Python runner, downstream Kafka files, dependency lock repair, dashboards, and unrelated charts are not included.

All paths below are relative to the repository root. Each row belongs to the stable checkpoint sequence defined above; the table order is not an instruction to expose a partially converted chart.

| Action | File | Change and reason |
|---|---|---|
| Modify | [`./charts/loki/Chart.yaml`](./charts/loki/Chart.yaml) | Bump to the next major version, 23.0.0 while the target remains 22.x; leave appVersion and dependencies unchanged. |
| Modify | [`./charts/loki/README.md`](./charts/loki/README.md) | Replace old configuration guidance, document the complete new API, and add the required Upgrading / 23.0.0 migration entry. |
| Create | [`./charts/loki/docs/configuration-migration.md`](./charts/loki/docs/configuration-migration.md) | Give the removed-key map, exported-role migration procedure, preserved default/custom name mapping, explicit integrations, and rollback limitations. |
| Modify | [`./charts/loki/values.yaml`](./charts/loki/values.yaml) | Remove startup aliases and builders; add native shared defaults, config/existingConfig on all 27 Loki roles, generated storage metadata, and the explicit UI/gateway/canary controls specified below. |
| Modify | [`./charts/loki/values.schema.json`](./charts/loki/values.schema.json) | Regenerate the draft-07 schema from values annotations; do not hand-edit. Keep native maps open and constrain source-independent metadata/reference shapes; source-dependent port checks belong after resolution. |
| Create | [`./charts/loki/templates/_components.tpl`](./charts/loki/templates/_components.tpl) | Centralize canonical role descriptors, activation, source metadata, known ports, UI eligibility, and workload target mapping without rendering application content. |
| Create | [`./charts/loki/templates/_config.tpl`](./charts/loki/templates/_config.tpl) | Implement source resolution, copied recursive merge, null errors, the private cache, normalized tpl context, YAML checks, final byte encoding, references, and checksums. |
| Modify | [`./charts/loki/templates/_helpers.tpl`](./charts/loki/templates/_helpers.tpl) | Remove legacy startup/storage renderers; make mode selection explicit; update discovery and gateway tenant/UI helpers to the new metadata and controls. Retain unrelated helpers. |
| Modify | [`./charts/loki/templates/config.yaml`](./charts/loki/templates/config.yaml) | Emit the unique generated objects from the cache in stable order, including shared and role-specific objects; do not evaluate app templates independently. |
| Delete | [`./charts/loki/templates/component-config.yaml`](./charts/loki/templates/component-config.yaml) | Remove the separate structuredConfig rendering path; config.yaml now emits every generated main configuration. |
| Modify | [`./charts/loki/templates/_pod.tpl`](./charts/loki/templates/_pod.tpl) | Use cached references/bytes, source-aware ports, fixed projection paths, explicit UI targets, and chart-owned flags including the advertised memberlist port. |
| Modify | [`./charts/loki/templates/_workload.tpl`](./charts/loki/templates/_workload.tpl) | Use canonical role activation and cache-aware pod rendering without changing workload names, selectors, volume claims, or recreate-job behavior. |
| Modify | [`./charts/loki/templates/_service.tpl`](./charts/loki/templates/_service.tpl) | Use destination-role ports, retain named ports and selectors, and avoid deriving the protocol from application or external content. |
| Modify | [`./charts/loki/templates/_route.tpl`](./charts/loki/templates/_route.tpl) | Resolve route backend port numbers from the actual target role rather than loki.server. |
| Modify | [`./charts/loki/templates/route.yaml`](./charts/loki/templates/route.yaml) | Replace remaining legacy global-port reads with the destination-role resolver for direct routes. |
| Modify | [`./charts/loki/templates/service-memberlist.yaml`](./charts/loki/templates/service-memberlist.yaml) | Retain the Service identity and named target; support declared memberlist ports and SRV bootstrap without assuming all endpoint ports are equal. |
| Modify | [`./charts/loki/templates/backend/query-scheduler-discovery.yaml`](./charts/loki/templates/backend/query-scheduler-discovery.yaml) | Use backend source-aware ports while retaining the SSD discovery Service identity and selection. |
| Modify | [`./charts/loki/templates/ingester/_helpers.tpl`](./charts/loki/templates/ingester/_helpers.tpl) | Use the ingester HTTP port for chart-managed rollout/downscale annotations without changing lifecycle endpoint semantics. |
| Modify | [`./charts/loki/templates/gateway/_helpers.tpl`](./charts/loki/templates/gateway/_helpers.tpl) | Use source-aware upstream endpoints and explicit gateway tenant/UI controls; preserve supported standard-protocol Nginx and Envoy behavior. |
| Modify | [`./charts/loki/templates/loki-canary/daemonset.yaml`](./charts/loki/templates/loki-canary/daemonset.yaml) | Use explicit tenant, basic-credential, and bearer inputs; remove inference from Loki auth_enabled and old monitoring tenant aliases. |
| Modify | [`./charts/loki/templates/NOTES.txt`](./charts/loki/templates/NOTES.txt) | Show source-aware Service addresses and forwarding commands; describe tenant/auth requirements without reading opaque external contents. |
| Modify | [`./charts/loki/templates/validate.yaml`](./charts/loki/templates/validate.yaml) | Replace forbidden-root-config and storage-inferred activation checks with observable legacy-key errors and the selected source/type/flag/port/protocol/UI contracts; retain unrelated validation. |
| Modify | [`./charts/loki/templates/backend/workload.yaml`](./charts/loki/templates/backend/workload.yaml) | Use the canonical backend activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/bloom-builder/workload.yaml`](./charts/loki/templates/bloom-builder/workload.yaml) | Use the canonical bloom-builder activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/bloom-gateway/workload.yaml`](./charts/loki/templates/bloom-gateway/workload.yaml) | Use the canonical bloom-gateway activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/bloom-planner/workload.yaml`](./charts/loki/templates/bloom-planner/workload.yaml) | Use the canonical bloom-planner activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/compactor/workload.yaml`](./charts/loki/templates/compactor/workload.yaml) | Use the canonical compactor activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/dataobj-builder/workload.yaml`](./charts/loki/templates/dataobj-builder/workload.yaml) | Use the canonical dataobj-builder activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/dataobj-compaction-planner/workload.yaml`](./charts/loki/templates/dataobj-compaction-planner/workload.yaml) | Use the canonical dataobj-compaction-planner activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. Replace embedded legacy server-port reads with destination-role ports. |
| Modify | [`./charts/loki/templates/dataobj-compaction-worker/workload.yaml`](./charts/loki/templates/dataobj-compaction-worker/workload.yaml) | Use the canonical dataobj-compaction-worker activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. Replace embedded legacy server-port reads with destination-role ports. |
| Modify | [`./charts/loki/templates/distributor/workload.yaml`](./charts/loki/templates/distributor/workload.yaml) | Use the canonical distributor activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/index-gateway/workload.yaml`](./charts/loki/templates/index-gateway/workload.yaml) | Use the canonical index-gateway activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/ingester/workload.yaml`](./charts/loki/templates/ingester/workload.yaml) | Use the canonical ingester activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/logline-compactor/workload.yaml`](./charts/loki/templates/logline-compactor/workload.yaml) | Use the canonical logline-compactor activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. Move CLI-only logline controls to the explicit root logline namespace where referenced. Replace embedded legacy server-port reads with destination-role ports. |
| Modify | [`./charts/loki/templates/logline-index-builder/workload.yaml`](./charts/loki/templates/logline-index-builder/workload.yaml) | Use the canonical logline-index-builder activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. Move CLI-only logline controls to the explicit root logline namespace where referenced. |
| Modify | [`./charts/loki/templates/logline-scheduler/workload.yaml`](./charts/loki/templates/logline-scheduler/workload.yaml) | Use the canonical logline-scheduler activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. Move CLI-only logline controls to the explicit root logline namespace where referenced. |
| Modify | [`./charts/loki/templates/overrides-exporter/workload.yaml`](./charts/loki/templates/overrides-exporter/workload.yaml) | Use the canonical overrides-exporter activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/pattern-ingester/workload.yaml`](./charts/loki/templates/pattern-ingester/workload.yaml) | Use the canonical pattern-ingester activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/querier/workload.yaml`](./charts/loki/templates/querier/workload.yaml) | Use the canonical querier activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. Move CLI-only logline controls to the explicit root logline namespace where referenced. |
| Modify | [`./charts/loki/templates/query-frontend/workload.yaml`](./charts/loki/templates/query-frontend/workload.yaml) | Use the canonical query-frontend activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. Move CLI-only logline controls to the explicit root logline namespace where referenced. |
| Modify | [`./charts/loki/templates/query-scheduler/workload.yaml`](./charts/loki/templates/query-scheduler/workload.yaml) | Use the canonical query-scheduler activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/read/workload.yaml`](./charts/loki/templates/read/workload.yaml) | Use the canonical read activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/ruler/workload.yaml`](./charts/loki/templates/ruler/workload.yaml) | Use the canonical ruler activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/ruler-querier/workload.yaml`](./charts/loki/templates/ruler-querier/workload.yaml) | Use the canonical ruler-querier activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/ruler-query-frontend/workload.yaml`](./charts/loki/templates/ruler-query-frontend/workload.yaml) | Use the canonical ruler-query-frontend activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/ruler-query-scheduler/workload.yaml`](./charts/loki/templates/ruler-query-scheduler/workload.yaml) | Use the canonical ruler-query-scheduler activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/write/workload.yaml`](./charts/loki/templates/write/workload.yaml) | Use the canonical write activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/monolithic/workload.yaml`](./charts/loki/templates/monolithic/workload.yaml) | Use the canonical single-binary activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/templates/table-manager/deployment.yaml`](./charts/loki/templates/table-manager/deployment.yaml) | Use the canonical table-manager activation/descriptor and resolve its cached configuration; preserve existing workload identity and chart-owned topology/lifecycle arguments. |
| Modify | [`./charts/loki/ci/default-monolithic-filesystem-values.yaml`](./charts/loki/ci/default-monolithic-filesystem-values.yaml) | Replace nested legacy Loki app values with a complete native config appropriate to this install scenario; preserve its topology, storage backend, routes, auth, and resource intent. |
| Modify | [`./charts/loki/ci/default-ssd-values.yaml`](./charts/loki/ci/default-ssd-values.yaml) | Replace nested legacy Loki app values with a complete native config appropriate to this install scenario; preserve its topology, storage backend, routes, auth, and resource intent. |
| Modify | [`./charts/loki/ci/default-values.yaml`](./charts/loki/ci/default-values.yaml) | Replace nested legacy Loki app values with a complete native config appropriate to this install scenario; preserve its topology, storage backend, routes, auth, and resource intent. |
| Modify | [`./charts/loki/ci/envoy-gateway-values.yaml`](./charts/loki/ci/envoy-gateway-values.yaml) | Replace nested legacy Loki app values with a complete native config appropriate to this install scenario; preserve its topology, storage backend, routes, auth, and resource intent. |
| Modify | [`./charts/loki/ci/ingress-values.yaml`](./charts/loki/ci/ingress-values.yaml) | Replace nested legacy Loki app values with a complete native config appropriate to this install scenario; preserve its topology, storage backend, routes, auth, and resource intent. |
| Modify | [`./charts/loki/ci/keda-querier-values.yaml`](./charts/loki/ci/keda-querier-values.yaml) | Replace nested legacy Loki app values with a complete native config appropriate to this install scenario; preserve its topology, storage backend, routes, auth, and resource intent. |
| Modify | [`./charts/loki/ci/non-default-values.yaml`](./charts/loki/ci/non-default-values.yaml) | Replace nested legacy Loki app values with a complete native config appropriate to this install scenario; preserve its topology, storage backend, routes, auth, and resource intent. |
| Modify | [`./charts/loki/ci/with-direct-route-api-values.yaml`](./charts/loki/ci/with-direct-route-api-values.yaml) | Replace nested legacy Loki app values with a complete native config appropriate to this install scenario; preserve its topology, storage backend, routes, auth, and resource intent. |
| Modify | [`./charts/loki/ci/with-gateway-api-values.yaml`](./charts/loki/ci/with-gateway-api-values.yaml) | Replace nested legacy Loki app values with a complete native config appropriate to this install scenario; preserve its topology, storage backend, routes, auth, and resource intent. |
| Create | [`./charts/loki/ci/fixtures/native-filesystem.yaml`](./charts/loki/ci/fixtures/native-filesystem.yaml) | Provide an explicit test-only TSDB/filesystem app map; replace hidden useTestSchema injection in focused tests. |
| Create | [`./charts/loki/ci/fixtures/native-s3.yaml`](./charts/loki/ci/fixtures/native-s3.yaml) | Provide an explicit test-only TSDB/S3 app map for distributed/scalable tests, without starting a broker or changing storage schemas. |
| Create | [`./charts/loki/examples/configuration/shared-values.yaml`](./charts/loki/examples/configuration/shared-values.yaml) | Show the minimal native shared configuration, explicit schema/storage, and visible chart-wiring defaults. |
| Create | [`./charts/loki/examples/configuration/component-values.yaml`](./charts/loki/examples/configuration/component-values.yaml) | Show a role difference, shared custom ports, UI agreement, and dedicated ruler native settings without another merge input. |
| Create | [`./charts/loki/examples/configuration/external-values.yaml`](./charts/loki/examples/configuration/external-values.yaml) | Show global/component external references, selected-key projection, fixed external ports, and owner restart duties. |
| Modify | [`./charts/loki/tests/backend/hpa_test.yaml`](./charts/loki/tests/backend/hpa_test.yaml) | Migrate values and assertions for backend hpa to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/backend/keda_scaledobject_test.yaml`](./charts/loki/tests/backend/keda_scaledobject_test.yaml) | Migrate values and assertions for backend KEDA ScaledObject to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/backend/serviceaccount_test.yaml`](./charts/loki/tests/backend/serviceaccount_test.yaml) | Migrate values and assertions for backend service account to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/backend/sidecar_securitycontext_test.yaml`](./charts/loki/tests/backend/sidecar_securitycontext_test.yaml) | Migrate values and assertions for backend sidecar securityContext to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/backend/sidecar_test.yaml`](./charts/loki/tests/backend/sidecar_test.yaml) | Migrate values and assertions for backend sidecar to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/backend/statefulset_test.yaml`](./charts/loki/tests/backend/statefulset_test.yaml) | Migrate values and assertions for backend workload to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/canary/annotations_test.yaml`](./charts/loki/tests/canary/annotations_test.yaml) | Migrate values and assertions for loki canary annotations to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/canary/bearer_token_test.yaml`](./charts/loki/tests/canary/bearer_token_test.yaml) | Migrate values and assertions for canary Kubernetes ServiceAccount bearer token authentication to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/canary/helm_test_test.yaml`](./charts/loki/tests/canary/helm_test_test.yaml) | Migrate values and assertions for canary helm test hook to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/canary/image_test.yaml`](./charts/loki/tests/canary/image_test.yaml) | Migrate values and assertions for canary image to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/canary/liveness_probe_test.yaml`](./charts/loki/tests/canary/liveness_probe_test.yaml) | Migrate values and assertions for canary liveness probe to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/canary/securitycontext_test.yaml`](./charts/loki/tests/canary/securitycontext_test.yaml) | Migrate values and assertions for canary securityContext to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/canary/serviceaccount_test.yaml`](./charts/loki/tests/canary/serviceaccount_test.yaml) | Migrate values and assertions for loki canary service account and image to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/chunks-cache/image_test.yaml`](./charts/loki/tests/chunks-cache/image_test.yaml) | Migrate values and assertions for chunks-cache memcached image to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/ci_storage_schema_test.yaml`](./charts/loki/tests/ci_storage_schema_test.yaml) | Keep the CI S3-vs-filesystem assertions against the migrated complete native CI values; select the relevant emitted config object by stable identity. |
| Modify | [`./charts/loki/tests/compactor/recreate_test.yaml`](./charts/loki/tests/compactor/recreate_test.yaml) | Migrate values and assertions for compactor StatefulSet recreate job to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/compactor/serviceaccount_test.yaml`](./charts/loki/tests/compactor/serviceaccount_test.yaml) | Migrate values and assertions for compactor service account to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/component-config/config_test.yaml`](./charts/loki/tests/component-config/config_test.yaml) | Replace structuredConfig with config; cover native maps, one template evaluation, source isolation, Secret content, and rejected surviving nulls. |
| Modify | [`./charts/loki/tests/component-config/pod_test.yaml`](./charts/loki/tests/component-config/pod_test.yaml) | Assert cached config references, the new exact-byte checksum contract, and unaffected sibling mounts for all generated storage kinds. |
| Modify | [`./charts/loki/tests/config_object_test.yaml`](./charts/loki/tests/config_object_test.yaml) | Assert preserved default/custom base and role names, metadata migration, external references/key projection, and explicit legacy-input rejection. |
| Modify | [`./charts/loki/tests/dataobj-builder/workload_test.yaml`](./charts/loki/tests/dataobj-builder/workload_test.yaml) | Migrate values and assertions for dataobj builder to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/dataobj-compaction-planner/workload_test.yaml`](./charts/loki/tests/dataobj-compaction-planner/workload_test.yaml) | Migrate values and assertions for dataobj compaction planner to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/dataobj-compaction-worker/workload_test.yaml`](./charts/loki/tests/dataobj-compaction-worker/workload_test.yaml) | Migrate values and assertions for dataobj compaction worker to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/distributor/exclude_default_zone_test.yaml`](./charts/loki/tests/distributor/exclude_default_zone_test.yaml) | Migrate values and assertions for zone aware migration excludeDefaultZone to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/distributor/keda_scaledobject_test.yaml`](./charts/loki/tests/distributor/keda_scaledobject_test.yaml) | Migrate values and assertions for distributor KEDA ScaledObject to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/distributor/pod_labels_test.yaml`](./charts/loki/tests/distributor/pod_labels_test.yaml) | Migrate values and assertions for distributor pod labels to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/distributor/shutdown_delay_test.yaml`](./charts/loki/tests/distributor/shutdown_delay_test.yaml) | Migrate values and assertions for distributor graceful drain to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/gateway/admin_test.yaml`](./charts/loki/tests/gateway/admin_test.yaml) | Migrate values and assertions for gateway admin and operational routes to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/gateway/envoy_test.yaml`](./charts/loki/tests/gateway/envoy_test.yaml) | Migrate values and assertions for gateway Envoy implementation to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/gateway/ingress_test.yaml`](./charts/loki/tests/gateway/ingress_test.yaml) | Migrate values and assertions for gateway Ingress to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/gateway/route_test.yaml`](./charts/loki/tests/gateway/route_test.yaml) | Migrate values and assertions for gateway HTTPRoute to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/ingester/hpa_test.yaml`](./charts/loki/tests/ingester/hpa_test.yaml) | Migrate values and assertions for ingester HPA to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/ingester/image_test.yaml`](./charts/loki/tests/ingester/image_test.yaml) | Migrate values and assertions for ingester image to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/ingester/keda_scaledobject_test.yaml`](./charts/loki/tests/ingester/keda_scaledobject_test.yaml) | Migrate values and assertions for ingester KEDA ScaledObject to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/ingester/pdb_test.yaml`](./charts/loki/tests/ingester/pdb_test.yaml) | Migrate values and assertions for ingester PodDisruptionBudget to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/ingester/pdb_zone_test.yaml`](./charts/loki/tests/ingester/pdb_zone_test.yaml) | Migrate values and assertions for ingester zone-aware PodDisruptionBudget to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/ingester/service_test.yaml`](./charts/loki/tests/ingester/service_test.yaml) | Migrate values and assertions for ingester service to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/ingester/serviceaccount_test.yaml`](./charts/loki/tests/ingester/serviceaccount_test.yaml) | Migrate values and assertions for ingester service account to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/ingester/statefulset_replicas_test.yaml`](./charts/loki/tests/ingester/statefulset_replicas_test.yaml) | Migrate values and assertions for ingester replicas and rollout-max-unavailable to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/ingester/zone_downscale_test.yaml`](./charts/loki/tests/ingester/zone_downscale_test.yaml) | Migrate values and assertions for ingester zone statefulsets rollout-operator downscale to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/ingester/zone_test.yaml`](./charts/loki/tests/ingester/zone_test.yaml) | Migrate values and assertions for ingester zone statefulsets to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/ingress_ui_test.yaml`](./charts/loki/tests/ingress_ui_test.yaml) | Migrate values and assertions for Ingress (direct) Loki UI to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/listenerset_test.yaml`](./charts/loki/tests/listenerset_test.yaml) | Migrate values and assertions for ListenerSet to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/logline-compactor/workload_test.yaml`](./charts/loki/tests/logline-compactor/workload_test.yaml) | Migrate values and assertions for logline compactor to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/logline-index-builder/workload_test.yaml`](./charts/loki/tests/logline-index-builder/workload_test.yaml) | Migrate values and assertions for logline index builder to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/logline-scheduler/workload_test.yaml`](./charts/loki/tests/logline-scheduler/workload_test.yaml) | Migrate values and assertions for logline scheduler to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/logline_query_test.yaml`](./charts/loki/tests/logline_query_test.yaml) | Migrate values and assertions for logline index in queries to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/memberlist_seed_test.yaml`](./charts/loki/tests/memberlist_seed_test.yaml) | Migrate to native complete seed lists; test old-ring alias rejection, enabled/disabled legacy migration intent, and preservation of intended old/new peers. |
| Modify | [`./charts/loki/tests/memcached_revision_history_limit_test.yaml`](./charts/loki/tests/memcached_revision_history_limit_test.yaml) | Migrate values and assertions for memcached revisionHistoryLimit to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/monolithic/image_test.yaml`](./charts/loki/tests/monolithic/image_test.yaml) | Migrate values and assertions for monolithic image to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/monolithic/recreate_test.yaml`](./charts/loki/tests/monolithic/recreate_test.yaml) | Migrate values and assertions for monolithic StatefulSet recreate job to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/monolithic/serviceaccount_test.yaml`](./charts/loki/tests/monolithic/serviceaccount_test.yaml) | Migrate values and assertions for single-binary service account to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/monolithic/sidecar_test.yaml`](./charts/loki/tests/monolithic/sidecar_test.yaml) | Migrate values and assertions for monolithic sidecar to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/monolithic/statefulset_test.yaml`](./charts/loki/tests/monolithic/statefulset_test.yaml) | Assert the direct monolithic count table, new literal default, zero, positive, missing/null omission, controller omission, and removal of storage clamping while migrating native fixture inputs. |
| Modify | [`./charts/loki/tests/notes_test.yaml`](./charts/loki/tests/notes_test.yaml) | Migrate values and assertions for Loki NOTES to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/overrides-exporter/deployment_test.yaml`](./charts/loki/tests/overrides-exporter/deployment_test.yaml) | Migrate values and assertions for override workload to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/pattern-ingester/service_test.yaml`](./charts/loki/tests/pattern-ingester/service_test.yaml) | Migrate values and assertions for pattern ingester service to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/querier/keda_scaledobject_test.yaml`](./charts/loki/tests/querier/keda_scaledobject_test.yaml) | Migrate values and assertions for querier KEDA ScaledObject to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/querier/pdb_test.yaml`](./charts/loki/tests/querier/pdb_test.yaml) | Migrate values and assertions for querier PodDisruptionBudget to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/querier/serviceaccount_test.yaml`](./charts/loki/tests/querier/serviceaccount_test.yaml) | Migrate values and assertions for querier service account to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/query-frontend/keda_scaledobject_test.yaml`](./charts/loki/tests/query-frontend/keda_scaledobject_test.yaml) | Migrate values and assertions for query-frontend KEDA ScaledObject to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/results-cache/image_test.yaml`](./charts/loki/tests/results-cache/image_test.yaml) | Migrate values and assertions for results-cache memcached image to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/results-cache/pdb_test.yaml`](./charts/loki/tests/results-cache/pdb_test.yaml) | Migrate values and assertions for results-cache PodDisruptionBudget to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/route_test.yaml`](./charts/loki/tests/route_test.yaml) | Migrate values and assertions for HTTPRoute (direct) to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/ruler/configmap_test.yaml`](./charts/loki/tests/ruler/configmap_test.yaml) | Migrate values and assertions for ruler configmap to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/ruler/dedicated_query_path_test.yaml`](./charts/loki/tests/ruler/dedicated_query_path_test.yaml) | Migrate values and assertions for ruler dedicated query path to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/ruler/image_test.yaml`](./charts/loki/tests/ruler/image_test.yaml) | Migrate values and assertions for ruler image to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/ruler/sidecar_test.yaml`](./charts/loki/tests/ruler/sidecar_test.yaml) | Migrate values and assertions for ruler sidecar to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/ruler/zone_awareness_test.yaml`](./charts/loki/tests/ruler/zone_awareness_test.yaml) | Migrate values and assertions for ruler ingester zone awareness to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/service/component_enabled_test.yaml`](./charts/loki/tests/service/component_enabled_test.yaml) | Migrate values and assertions for service not rendered when component enabled is false to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/service/headless_annotation_overrides_test.yaml`](./charts/loki/tests/service/headless_annotation_overrides_test.yaml) | Migrate values and assertions for headless service annotation overrides to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/service/headless_label_overrides_test.yaml`](./charts/loki/tests/service/headless_label_overrides_test.yaml) | Migrate values and assertions for headless service annotation overrides to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/service/ip_family_test.yaml`](./charts/loki/tests/service/ip_family_test.yaml) | Migrate values and assertions for service ipFamilyPolicy and ipFamilies to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/service/publish_not_ready_addresses_test.yaml`](./charts/loki/tests/service/publish_not_ready_addresses_test.yaml) | Migrate values and assertions for service publishNotReadyAddresses to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/values_schema_test.yaml`](./charts/loki/tests/values_schema_test.yaml) | Assert open native maps, typed ports/references, observable legacy-key diagnostics, and retained parent-chart/global value support. |
| Modify | [`./charts/loki/tests/workload.yaml`](./charts/loki/tests/workload.yaml) | Migrate values and assertions for Compactor workload tests to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/workload_extra_containers_test.yaml`](./charts/loki/tests/workload_extra_containers_test.yaml) | Migrate values and assertions for workload extra and init containers to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/workload_go_settings_test.yaml`](./charts/loki/tests/workload_go_settings_test.yaml) | Migrate values and assertions for Go runtime settings (GOMEMLIMIT / GOGC) injection to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/workload_maxsurge_test.yaml`](./charts/loki/tests/workload_maxsurge_test.yaml) | Migrate values and assertions for distributor and querier maxSurge accepts percentages to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/workload_pod_settings_test.yaml`](./charts/loki/tests/workload_pod_settings_test.yaml) | Migrate values and assertions for workload pod settings to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/workload_replicas_test.yaml`](./charts/loki/tests/workload_replicas_test.yaml) | Assert explicit/null/controller replica emission and mode-aware conflict checks; inactive roles' defaults must not create workloads or conflicts. |
| Modify | [`./charts/loki/tests/write/image_test.yaml`](./charts/loki/tests/write/image_test.yaml) | Migrate values and assertions for write image to native fixtures/new controls while retaining the existing behavior coverage. |
| Modify | [`./charts/loki/tests/write/statefulset_test.yaml`](./charts/loki/tests/write/statefulset_test.yaml) | Migrate values and assertions for write workload to native fixtures/new controls while retaining the existing behavior coverage. |
| Create | [`./charts/loki/tests/component-config/activation_test.yaml`](./charts/loki/tests/component-config/activation_test.yaml) | Test every registry role, all deployment modes/transitions, zero replicas, enabled false/null, table-manager, and dedicated/zone workload parity. |
| Create | [`./charts/loki/tests/component-config/cache_test.yaml`](./charts/loki/tests/component-config/cache_test.yaml) | Test one construction per role, object/pod reuse in either request order, shared-object deduplication, recursive-resolution errors, and chart-instance isolation. |
| Create | [`./charts/loki/tests/component-config/merge_test.yaml`](./charts/loki/tests/component-config/merge_test.yaml) | Test recursive maps, complete list replacement, explicit false/zero/empty string/list, input copying, nested null errors, YAML failures, and scalar template types. |
| Create | [`./charts/loki/tests/component-config/external_test.yaml`](./charts/loki/tests/component-config/external_test.yaml) | Test global/component precedence, null inheritance, invalid reset syntax, reference validation, custom key projection, ignored shared maps, and absent external checksums. |
| Create | [`./charts/loki/tests/component-config/ports_test.yaml`](./charts/loki/tests/component-config/ports_test.yaml) | Test shared custom ports, rejected component divergence, fixed external destinations, mixed-source addresses, memberlist advertisement, and standard-protocol constraints. |
| Create | [`./charts/loki/tests/component-config/arguments_test.yaml`](./charts/loki/tests/component-config/arguments_test.yaml) | Test reserved argument spellings across global/default/component inputs, chart-owned UI/memberlist flags, and preserved supported CLI-only features. |
| Create | [`./charts/loki/tests/component-config/defaults_test.yaml`](./charts/loki/tests/component-config/defaults_test.yaml) | Test that only approved wiring defaults are populated, optional storage/cache/schema blocks are not injected, and runtime-file updates do not change main checksums. |
| Create | [`./charts/loki/ci/fixtures/config-cache-contexts/Chart.yaml`](./charts/loki/ci/fixtures/config-cache-contexts/Chart.yaml) | Define two local Loki dependency aliases for real context-isolation tests. |
| Create | [`./charts/loki/ci/fixtures/config-cache-contexts/values.yaml`](./charts/loki/ci/fixtures/config-cache-contexts/values.yaml) | Provide complete native monolithic inputs and distinct child markers. |
| Create | [`./charts/loki/ci/fixtures/config-cache-contexts/templates/context-probe.yaml`](./charts/loki/ci/fixtures/config-cache-contexts/templates/context-probe.yaml) | Call production helpers using actual sibling dependency contexts and expose test assertions. |
| Create | [`./charts/loki/ci/fixtures/config-cache-contexts/tests/context_test.yaml`](./charts/loki/ci/fixtures/config-cache-contexts/tests/context_test.yaml) | Assert sibling content/reference isolation under both request orders. |
| Create | [`./charts/loki/ci/fixtures/config-cache-contexts/.gitignore`](./charts/loki/ci/fixtures/config-cache-contexts/.gitignore) | Exclude generated fixture charts/ and Chart.lock from version control. |

### 10. Verify unchanged integrations without gratuitous edits

The selected snapshot's `templates/networkpolicy.yaml`, `templates/monitoring/servicemonitor.yaml`, and `templates/table-manager/servicemonitor.yaml` already use named metrics ports or namespace-scoped rules. They are verification targets, not planned source changes. The same applies to unrelated ServiceAccount, HPA/KEDA, PDB, ingress, listener-set, cache-server, and dashboard templates unless a test identifies a required configuration-contract change. A newly required file change must be added to this inventory and reviewed before implementation expands into it.

`templates/runtime-configmap.yaml` continues reading the separate runtime map and is also a verification target, not a startup-pipeline rewrite. The published branch has no separate enterprise license generator to redesign; preserve generic image and extra-volume/license mounts, and keep native enterprise configuration with its intended binary. Do not add an enterprise convenience layer that the selected branch does not have.

The existing `ci/lint.sh` and root Makefile remain unchanged. Invoke existing schema and test targets rather than restoring the excluded Python harness. Do not modify `.github` workflows or an unrelated chart in this one-chart contribution.

### 11. Verification and stop conditions

1. **Schema and Helm contracts:** regenerate with `make helm-schema HELM_CHART=loki` and confirm reproducibility. Run `make helm-unittest HELM_CHART=loki` using the normal toolchain. The native fixtures replace useTestSchema rather than emulate its old injection. Test the chart's post-coalescing contract, not a new matrix intended to prove all Helm versions retain the same nulls.
2. **Sources and rendering:** exercise generated ConfigMap/Secret and global/component external combinations; generated/external identity disjointness, external sharing, distinct-name ownership transition; exact external key projection; disabled, null-enabled and zero-replica roles; all 27 descriptors; modes and transition aliases; zones; dedicated rulers; byte/checksum equality; one cache construction; recursive requests; and isolation from sibling/dependency contexts.
3. **Types, flags, ports, and paths:** test false/zero/empty values, nested null diagnostics, YAML errors and non-map output, scalar template types, caller-order stability, reserved-flag encodings across global/default/component/logline sources, direct monolithic count cases and mode-aware defaults, native replacements for root builder aliases, shared custom ports, mixed-source direct addresses, UI agreement, standard protocols, and rejection of unsupported server prefixes/TLS. Keep canary/gateway tenant and credential checks independent of Loki auth_enabled.
4. **Install and migration fixtures:** strict-lint and render each complete CI/example scenario with explicit native storage/schema values. Compare retained workload names, selectors, claim names/templates, mounts, and default/custom generated configuration names against the old release. Config contents/checksums can change, but existing object-name conventions and data identities must be preserved. Validate the exported native files with the intended pinned Loki binary, target, environment and files. An older binary is not used to certify a target introduced only by a newer optional component.
5. **Runtime gates:** before claiming deployment compatibility, verify generated-to-external ownership migration and rollback, memberlist SRV resolution and joining under shared custom/mixed-source ports, main-config changes restarting only intended workloads, runtime updates retaining their reload behavior, external-content rotation procedures, readiness/API/gateway/canary continuity, and upgrade/rollback with retained PVCs. These checks require a deliberately selected staging environment and are not authorized or performed by drafting.

A schema, Helm, or runtime failure blocks the relevant claim. Do not call a fixture's successful render application validation, and do not call binary validation proof of discovery or a safe operational cutover. If source assumptions or interface choices fail, record the result and return to the author; do not introduce another configuration source, hidden rewrite, or storage-semantic parser to make tests pass.

### 12. Publication and downstream handoff

The final implementation must remain one chart, use the next major chart version, and include the migration guide. Human-authored commit messages and DCO sign-offs remain required. Keep the required AI-assistance disclosure in any future PR description. The author, not an AI-generated reply, responds to maintainer review comments under repository policy.

Use amendments for unpublished commits and follow-up commits for #1105, as selected by the author. This drafting approval is not authorization to rewrite reviewed history, push implementation commits, or publish additional PRs.

The migration guide follows Security and credential handling above when exporting the old chart-rendered mounted file rather than dumping expanded in-memory configuration. Literal expressions intended for Loki, such as ruler-template braces, must be escaped once for the new Helm map or kept in a complete external file; blindly copying them into a templated native map can reinterpret them as Helm expressions. CLI arguments and separately mounted files still require their own review.

Preserving configuration object names does not promise a restart-free major upgrade. New canonical file bytes and checksums can roll generated workloads on the first migration. Document that expected change and verify graceful rollout separately from preservation of names, selectors, and PVCs.

Only after the generic replacement is implemented and separately approved should the unpublished Kafka-ingester branch replace structuredConfig inputs with the native role API and consume the new registry/source interfaces. Its migration examples retain their separate manual safety gates. Their adaptation is not implicitly implemented or published by this design plan.

## Reconciliation with the Approved Drafting Context

The predecessor is [discussion_summary.md](discussion_summary.md). This reconciliation compares the approved context with the design decisions; it is not an independent quality review or runtime verification.

**Unresolved contradictions: none.** The temporary generated-name inconsistency was resolved by the author in favor of preserving existing configuration names and is reflected in both the Technical Plan and Detailed Implementation Plan.

| Context requirement | Final design treatment |
|---|---|
| Replace the historical pipeline with a native shared map and component maps | Retained. The major release removes the listed startup aliases and does not add an old/new switch or extra string merge source. |
| Shared literal generated ports; fixed external ports and paths | Retained. Component divergence is rejected for generated roles, and source-aware metadata selects destination ports without evaluating another role's content. |
| Shared role artifact, one template evaluation, no sibling mutation | Retained. The author selected and reaffirmed a private per-render cache, copied inputs, stable context, and exact byte reuse. |
| External configuration is opaque and not another merge layer | Retained. External precedence and null inheritance are explicit, conflicting component maps fail, and unused shared app content is not inspected as external content. |
| Preserve data identities and keep Kafka/storage migration separate | Retained. Workload/PVC identities are preserved, existing generated-name conventions remain, and downstream Kafka adaptation is a separate authorized task. |

The following refinements answer questions left open in the context and were approved during drafting:

- Reject application-map nulls that survive Helm processing. Leave Helm-native removal intact and do not add a separate Helm-version merge test matrix.
- Use a private render cache rather than explicit result passing or deterministic re-rendering.
- Supply ports and visible chart-wiring defaults, not optional shared application branches that require deletion.
- Keep explicit UI workload selection and the first release's standard HTTP/gRPC protocol and path contract.
- Preserve the separate runtime interface and give canary, gateway, UI, and CLI-only controls the concrete locations listed in the implementation plan.

Two concrete interface details were added and approved while resolving the implementation contract:

| Added detail | Reason and recorded author resolution |
|---|---|
| `configStorage.name` for a literal generated base name, with empty selecting the existing default | Carries an old custom resolved name forward without restoring separate generated/mounted content sources. It was presented with the preserved-name rules and approved in the Detailed Implementation Plan. |
| Chart-owned memberlist advertised-port argument | Source inspection showed a separate advertised-port default. The author explicitly chose a chart-owned argument instead of requiring a second native port value. |

The 2026-12-16 commit-history decision is also recorded: amend unpublished commits as appropriate, add follow-up commits to reviewed PR #1105, and do not rewrite that reviewed history. This is a workflow constraint, not a new configuration source or dependency.

No architecture, runtime check, or upstream approval is implied beyond the decisions and evidence stated here. The implementation and runtime verification gates remain outstanding. No production files, implementation commits, or public PR content were changed during this drafting workflow.

## Finalization

All drafting sections are approved. On 2026-12-16, the author selected the repository-root destination [loki-component-configuration.md](loki-component-configuration.md), required that it remain uncommitted, and directed that the published root README remain unchanged. Both the source draft and the finalized document are at the repository root, so their relative repository links use the same base directory.

Independent design review can follow the saved document. Implementation, public PR updates, and commits are separate tasks and have not been performed by this drafting workflow.



## Post-Review Resolution

On 2026-12-16 the author accepted all eleven Major proposals for design-text application. The revision adds generator/external identity separation, an ownership transition procedure, an exact argument/native-field contract including logline extras, direct monolithic replica semantics, the missing root-alias migration rules, stable checkpoints, bounded cache rationale and concrete test drivers, an authoritative role-ID table, feature-level credential guidance, and the operative protocol restriction.

The reviewed 874-line version and accepted proposal are preserved with the resolution record. Applying these edits does not change the original review's findings or establish an independent pass for this revision. The four Nits were not part of this batch and are not marked resolved; overlapping wording may have improved where a Major required replacing it. Runtime/application gates and actual future implementation tests remain outstanding.

No production file, implementation commit, branch, root README, or PR content was changed by this resolution. The document and reports remain uncommitted. Implementation and publication still require separate requests.

*Drafted with EGM*
