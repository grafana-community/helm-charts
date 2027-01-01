# Goldfish Annotated Review Report

**Target:** [loki-component-configuration.md](loki-component-configuration.md), full file, reviewed lines 1–874.  
**Findings:** [consolidated_review_report.md](consolidated_review_report.md), Major actions M-01 through M-11 only.  
**Target SHA-256:** `637d67d7c6022609cd953d4645b6907ef5955bb3c87dce303ac5eeead68053dc`  
**Date:** 2026-12-16  
**Status:** Proposed solutions only. No changes applied to the design or implementation. Nothing committed or published.

All 11 Major actions are classified **PROPOSE FIX**, without changing their severity. The four Nits are outside this Major-only proposal. No finding is contested or escalated.

These proposals retain the author's selected native-map interface, port policy, rejected surviving nulls, private cache, explicit UI workload control, standard protocols, and generated-name convention. M-04 selects count behavior, M-03 specifies argument restrictions, and M-08 expands the test-only file boundary. Those details require approval before they become design requirements.

## Prioritized Findings & AI Suggestions

### M-01: Separate generated and external identities [Design / Intermediate Zoom Out] — Severity: Major

- **Affected Scope:** [300–344](loki-component-configuration.md#L300-L344), Source selection and Generated rendering and object emission.
- **Discrepancy Description:** An external reference can select a ConfigMap/Secret emitted by the same render.
- **Rationale:** This contradicts the promised separation of generated and separately managed content and can create ownership or mount failures.
- ***AI Suggestion:*** **PROPOSE FIX**
- ***Justification:*** The necessary information is already present in source/object metadata. No cluster lookup or new ownership subsystem is needed.
- ***Proposed Edit:*** Insert this invariant under Source selection and enforce it before object emission:

> Within this Loki chart instance, the set of main-config-generator identities and the set of selected external identities must be disjoint by namespace, kind, and name. Different data keys do not change object ownership. Multiple roles may share a genuinely external object. Reject these overlaps using resolved metadata before producing manifests.

Compare against main configuration objects actually emitted: an unused shared object is not a current-render collision. A complete object supplied through the existing `extraObjects` extension point is not a main-config-generator output. This invariant does not inspect every parent/sibling chart or establish previous-release ownership; owners remain responsible for those boundaries, and M-02 covers the documented ownership transition.

**Acceptance:** Test shared-generated/external and role-generated/external collisions, different keys in one colliding object, both generated storage kinds, same name with different kinds, and permitted external/external sharing. Errors identify roles and object identities, not file contents.

### M-02: Define configuration ownership handoff [Design / Intermediate Zoom Out] — Severity: Major

- **Affected Scope:** [300–313](loki-component-configuration.md#L300-L313) and [387–396](loki-component-configuration.md#L387-L396), Source selection and Migration.
- **Discrepancy Description:** Exporting a file does not define how a release-owned object survives omission from an upgrade while becoming an external mount target.
- **Rationale:** Keeping its name in `existingConfig` can leave a reference to an object that Helm removes during the upgrade.
- ***AI Suggestion:*** **PROPOSE FIX**
- ***Justification:*** A distinct-name migration is smaller than same-name adoption, retention annotations, or automatic ownership transfer.
- ***Proposed Edit:*** Add this generated-to-external procedure:

1. Save the old values/manifests and identify configuration objects owned by the old release.
2. Export the mounted role files safely. Create and verify separately managed copies under different names for objects whose ownership would change.
3. Confirm the copies satisfy the new external port, path, argument, and UI contract before changing `existingConfig`.
4. Upgrade using those references. Keep the saved old values/content and external copies through the rollback window.
5. For rollback, restore and verify the old release before removing any external copy that might still be referenced.

The initial migration does not support same-name ownership adoption. An object that was already independently managed may retain its name. Objects that remain generated preserve the agreed naming convention; the different-name requirement concerns an ownership transition, not a blanket rename.

**Acceptance:** Add generated-to-external upgrade and rollback scenarios. The procedure must be verified; no ownership/deletion experiment has been performed by this proposal.

### M-03: Complete reserved argument and native-field rules [Readiness / Codebase Details] — Severity: Major

- **Affected Scope:** [543–576](loki-component-configuration.md#L543-L576) and [635–642](loki-component-configuration.md#L635-L642), Inputs and Chart-owned arguments.
- **Discrepancy Description:** `logline.extraArgs` bypasses the three enumerated validation sources; the remaining reserved fields/flags are only described as categories.
- **Rationale:** A retained user argument can change a listener or target behind the chart's wiring.
- ***AI Suggestion:*** **PROPOSE FIX**
- ***Justification:*** A fixed, explicit contract and preserved argument provenance close this gap without copying Loki's complete flag parser.
- ***Proposed Edit:*** Replace the open-ended category with Appendix A.

Validate all four user sources: `global.extraArgs`, `defaults.extraArgs`, the active component's `extraArgs`, and `logline.extraArgs` wherever logline workloads/querying append it. Keep them separate from trusted chart-generated arguments until validation finishes. A workload `$args` list containing logline extras is not wholly trusted.

Normalize a leading `-` or `--` and read the flag name before the first `=`. Reject reserved names with assigned or separated values. Do not substring-match opaque values: `--some-option=--target=all` is not a target flag. Reject dynamic flag names or whole tokens that become flags through environment expansion; use `--literal-name=$(ENV)` for expanding values.

Keep normal precedence for unreserved arguments. This proposal does not silently reserve every chart-generated tuning argument. Document the reserved-controls restriction as a deliberate major-version exception to old extra-argument behavior.

**Acceptance:** Test reserved names through every retained source, including actual logline workload/query paths, alternate dash/value forms, and dynamic whole tokens. Retain positive unreserved/opaque-value cases.

### M-04: Select direct monolithic count semantics [Implementation Readiness] — Severity: Major

- **Affected Scope:** [585–592](loki-component-configuration.md#L585-L592), Role activation and workload identity.
- **Discrepancy Description:** The old storage helper controls monolithic replica count as well as mode activation.
- **Rationale:** Removing that input leaves actual pod-count behavior unspecified.
- ***AI Suggestion:*** **PROPOSE FIX**
- ***Justification:*** Counts should follow explicit workload controls, not a partial interpretation of application storage.
- ***Proposed Edit:*** Adopt Appendix B. Set the chart's literal default to `singleBinary.replicas: 1`, replacing old literal zero plus helper clamping. Honor explicit nonnegative counts when not controller-managed. Omit the field for post-coalescing missing/null or enabled HPA/KEDA. Retain their mutual exclusion and Kubernetes PVC/kind constraints.

Make mode-conflict validation consider active roles. The inactive default of one must not create a monolithic workload or conflict in Distributed mode.

**Migration warning:** Old explicit zero, or positive counts ignored by the old storage clamp, can change actual counts when copied unchanged. Capture the old emitted/live controller count and normalize the new input deliberately. To retain one pod, remove an old pinned zero to take the new default or set one explicitly.

**Acceptance:** Update monolithic and generic replica assertions for all Appendix B cases. Do not certify multi-replica storage suitability merely because the count renders.

### M-05: Retire non-loki builder conveniences explicitly [Codebase Details] — Severity: Major

- **Affected Scope:** [543–584](loki-component-configuration.md#L543-L584), Migration inputs and defaults.
- **Discrepancy Description:** The migration list omits root inputs consumed only by the old application builder.
- **Rationale:** Removing the builder can silently drop old-ring joining or configured table-manager retention.
- ***AI Suggestion:*** **PROPOSE FIX**
- ***Justification:*** Native replacements preserve intent without restoring hidden transformations.
- ***Proposed Edit:*** Add these rows to the removed-input inventory:

| Retired input | Explicit native replacement |
|---|---|
| `migrate.fromDistributed.enabled` / `.memberlistService` | If enabled before, include the old reachable memberlist address explicitly in the complete `config.memberlist.join_members` list, alongside the intended new seed. If false before, do not invent an old seed. |
| `tableManager.retention_deletes_enabled` | Preserve the rendered value in native `table_manager.retention_deletes_enabled` in shared or table-manager role config. |
| `tableManager.retention_period` | Preserve the rendered native duration/value in `table_manager.retention_period`; do not reinterpret its units. |

Remove their defaults and builder branches. Reject observable remaining aliases, including false/zero. The closed root schema may reject retired root `migrate` before templates run; document its replacement rather than adding fake defaults to force a custom template error. Nested aliases that reach the migration validator receive path-specific errors.

Do not remove `tableManager.enabled`, deployment-mode transitions, or ingester zone-migration controls: those are different interfaces. Nulls already erased by Helm remain outside detection.

**Acceptance:** Test complete seed-list preservation, false migration adding no old seed, retention preservation, and rejected false/zero aliases. List replacement must not accidentally remove the intended new seed.

### M-06: Add stable implementation checkpoints [Implementation Readiness] — Severity: Major

- **Affected Scope:** [533–642](loki-component-configuration.md#L533-L642), [643–804](loki-component-configuration.md#L643-L804), and Verification.
- **Discrepancy Description:** Numbered topics do not define stable intermediate chart states.
- **Rationale:** An implementer must currently invent which consumers and tests switch atomically.
- ***AI Suggestion:*** **PROPOSE FIX**
- ***Justification:*** Preparation can remain inactive until one coordinated replacement without adding a public compatibility mode.
- ***Proposed Edit:*** Add the three checkpoints in Appendix C, each with a bounded file group, active behavior, and pass criteria.

Do not remove old defaults before consumers, schema, and fixtures are ready to switch together. Do not publish a partially converted tree as a stable checkpoint. Keep the existing commit policy: unpublished coherent work may be amended, while reviewed #1105 history receives follow-up commits.

### M-07: Justify the selected cache without overstating necessity [Zoom Out reviewers] — Severity: Major

- **Affected Scope:** [171–225](loki-component-configuration.md#L171-L225) and [593–610](loki-component-configuration.md#L593-L610), Cache objective and construction.
- **Discrepancy Description:** Exact single evaluation adds machinery beyond deterministic byte equality, without a demonstrated necessity or performance result.
- **Rationale:** Author selection alone does not establish that this is the smallest implementation.
- ***AI Suggestion:*** **PROPOSE FIX**
- ***Justification:*** Keep the selected approach, but state its concrete integration trade-off and stop presenting alternatives as inherently insufficient for deterministic correctness.
- ***Proposed Edit:*** Replace the standalone single-evaluation justification with:

> The user-facing requirement is agreement between the generated file bytes, pod checksum, and contract checks, without cross-role input mutation. The selected cache lets the existing object and pod templates request that result through their root-context/role boundary without threading another rendered-config parameter through every caller. Exactly one construction per generated identity is an internal invariant of this implementation, not a separate end-user capability or a performance claim.

Also state:

> A pure deterministic renderer invoked more than once can also satisfy byte equality under the supported expression contract. No benchmark rules that alternative out. The author selects cached reuse at the cost of state, ordering, recursion, and isolation tests; the design does not claim the alternative is incorrect.

Update Goal 3, the cache section, and alternative disposition in place. Do not add another clarification layer. This is a proposed adjudication, not proof that another simplicity review will prefer the cache. If that maintenance cost is not accepted, change the rendering approach rather than inventing a performance justification.

### M-08: Specify an executable cache test recipe [Codebase Details] — Severity: Major

- **Affected Scope:** [593–610](loki-component-configuration.md#L593-L610) and [643–804](loki-component-configuration.md#L643-L804), Cache and closed file inventory.
- **Discrepancy Description:** Outcomes are listed, but first-caller, recursion, and dependency-isolation drivers are not designed.
- **Rationale:** Adding a suite filename does not tell the implementer how to force and observe those conditions.
- ***AI Suggestion:*** **PROPOSE FIX**
- ***Justification:*** Existing templated extra objects can drive the production helpers; one small parent fixture covers actual dependency contexts.
- ***Proposed Edit:*** Adopt Appendix D. Keep driver text in the planned cache suite and use the existing `templates/extra-manifests.yaml` extension point. Add only the five named test-fixture paths for actual sibling contexts. No production debug values, Python runner, or Helm-version merge framework is added.

Five scratch-only mechanism tests passed using the normal test container: object-first, pod-first, separate roots without Values mutation, and both orders across actual sibling Helm dependency contexts. They use probe helpers, not a future Loki implementation. Production integration and recursion tests remain unverified.

The nested fixture's existing-Makefile command is a required recorded checkpoint check. It is not automatically covered by current root-chart CI. This proposal leaves CI unchanged; automatic enforcement of that additional command would require a separate approved CI edit.

### M-09: Name objects by configuration-role ID [Comprehension / Zoom Out] — Severity: Major

- **Affected Scope:** [585–622](loki-component-configuration.md#L585-L622), Roles and naming.
- **Discrepancy Description:** “Canonical target/role name” does not choose between values key, role ID, and executable target.
- **Rationale:** Monolithic and dedicated ruler roles can acquire different object names depending on that interpretation.
- ***AI Suggestion:*** **PROPOSE FIX**
- ***Justification:*** One explicit mapping removes the ambiguity without changing the approved naming framework.
- ***Proposed Edit:*** Replace that phrase with:

> A role-specific generated name is the resolved base plus `-` plus the configuration-role ID in Appendix E. The executable target selects process modules only and is not an object-name input. A generated role with no differences may use the shared base object.

Use that same role ID for cache role entries and zone reuse. Monolithic uses `single-binary`, not `all`. Distinguish actual preserved per-role names from new role-config support; the reviewed branch emitted only five role-specific cases.

### M-10: Add the feature security contract [Design critic] — Severity: Major

- **Affected Scope:** [254–288](loki-component-configuration.md#L254-L288) and [387–396](loki-component-configuration.md#L387-L396), Interface and migration.
- **Discrepancy Description:** The feature section lacks credential exposure guidance, although the full document warns about exports later.
- **Rationale:** Users can publish sensitive exports or mistake a generated Secret for protection from Helm rendering/release access.
- ***AI Suggestion:*** **PROPOSE FIX**
- ***Justification:*** A short normative subsection is sufficient; no new secret-management feature is needed.
- ***Proposed Edit:*** Move/reference the late guidance in a feature security subsection:

> Configuration exports may contain credentials. Prefer the old chart-rendered mounted file to expanded runtime output, inspect it before sharing, and preserve supported credential references where possible. Never commit or publish an unredacted export. A ConfigMap does not protect secret content. Generating a Secret does not remove secret material from supplied values, rendered output, release state/history, or authorized Helm access; base64 is not encryption. Environment placeholders require matching pod injection and environment expansion. External owners manage their objects, access controls, credential updates, and required restarts.

Do not duplicate this warning throughout the document, add a heuristic secret detector, or claim cluster RBAC/encryption was verified.

### M-11: Put the selected protocol rule in the operative section [Feature reviewers] — Severity: Major

- **Affected Scope:** [353–360](loki-component-configuration.md#L353-L360), Port, path, and protocol wiring.
- **Discrepancy Description:** The architecture leaves TLS/prefix overrides open although later sections reject them for the first release.
- **Rationale:** A reader can implement or rely on an unsupported integration from the operative wording.
- ***AI Suggestion:*** **PROPOSE FIX**
- ***Justification:*** Replace the stale paragraph rather than explain around it with another section.
- ***Proposed Edit:*** Use:

> The first replacement release supports the existing plain HTTP/gRPC integrations and standard readiness, build-info, metrics, API, and UI paths. Nonempty HTTP/gRPC listener TLS maps and a nonempty server HTTP path prefix are unsupported for generated roles and fail the explicit contract below. Replacing probes or gateway snippets does not opt into those listener modes. External owners provide files with the same integration contract; Helm cannot inspect them. Ordinary native client/storage TLS is not prohibited by this listener restriction.

Then separate address/probe ownership:

> Listener addresses must remain pod-network reachable. Keep normal wildcard defaults and do not infer reachability of arbitrary literals or environment addresses. Existing Kubernetes probe overrides remain user-owned settings; they do not expand supported listener protocols or prefixes. Default probes use the standard unauthenticated endpoints. Custom probe behavior is not inferred from application configuration.

Link alternatives to this selected rule. Appendix A supplies exact generated-field acceptance instead of an unfinished “known fields” category.

## Appendix A — Reserved controls and native-field policy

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

## Appendix B — Monolithic replicas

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

## Appendix C — Stable checkpoints

| Checkpoint | Change boundary and active behavior | Required checks |
|---|---|---|
| A: inactive preparation | Add private helper definitions, explicit native test data, and helper tests through test-local contexts. Old public values and renderer remain active. No new user API or compatibility toggle. | Existing tests/lint pass; added helper checks pass; existing default rendered behavior unchanged. |
| B: atomic replacement | Switch defaults/schema, renderer/emitter/mounts, all wired consumers, argument validation, mode/count rules, legacy diagnostics, native CI/test fixtures/assertions, and minimum API/upgrade docs together. Remove the old active pipeline. | Reproducible schema; full tests; complete CI/example lint/render; source/ownership/type/flag/port/replica checks pass. No partially converted public consumer. |
| C: operational acceptance | Complete operator examples/runbook and required source-transition/runtime evidence. Fix verified defects within their intended scope. | Extra dependency-context fixture check below; intended binary validation; required staging gates before compatibility claims. No unperformed runtime test marked passed. |

Internal inactive preparation is not another supported configuration source. A stable checkpoint cannot be a partially switched chart. PR #1105 retains follow-up review commits; unpublished coherent local fixes may be amended before publication.

## Appendix D — Cache test recipe and exact added files

### Main-chart cases through the existing extraObjects facility

Use the already planned `tests/component-config/cache_test.yaml`. Select only production `templates/extra-manifests.yaml` for the driver cases; underscore helper definitions remain available. The existing facility accepts multiline string objects and evaluates them with `tpl`.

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

### Real dependency-context fixture

Add these five test-only paths to the allowlist:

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

### Mechanism evidence and limits

Five scratch-only tests passed on `helmunittest/helm-unittest:4.2.0-1.1.0`: three through the existing extraObjects path for caller order/root isolation, and two with actual sibling Helm dependency contexts. Those prototypes use small probe helpers—not the future Loki renderer.

- ExtraObjects prototype/results: `/private/var/folders/gd/rbnlxh4d7jz721_l4mbbbqvc0000gp/T/opencode/loki-resolution-harness-4zt86vus/`
- Sibling-context prototype/results: `/private/var/folders/gd/rbnlxh4d7jz721_l4mbbbqvc0000gp/T/opencode/loki-alias-harness-dixegn9o/`

This establishes a feasible driver mechanism only. Production helper integration, recursion, full alias fixture behavior, Loki validity, and runtime behavior remain unverified. No prototype files were added to the repository.

## Appendix E — Authoritative configuration identity mapping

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

## Source verification and approval boundary

Source checks used `opencode/loki-component-config` at `50bbcbec967fcb5bc47fc22f30d04860aa5288b9`, not the cumulative checkout. They confirmed the old literal replica default/clamp, HPA/KEDA controls, extraObjects multiline-string facility, parameterized Makefile target, old builder inputs, and the role/module mapping.

The fixed flags and native server names were checked in Loki `v3.7.11` source, not a running binary:

- [Config-file flags](https://github.com/grafana/loki/blob/v3.7.11/pkg/loki/config_wrapper.go)
- [Target and legacy-read registration](https://github.com/grafana/loki/blob/v3.7.11/pkg/loki/loki.go)
- [Server native fields and flags](https://github.com/grafana/loki/blob/v3.7.11/vendor/github.com/grafana/dskit/server/server.go)
- [Memberlist bind fields/flags](https://github.com/grafana/loki/blob/v3.7.11/vendor/github.com/grafana/dskit/kv/memberlist/tcp_transport.go)
- [Memberlist advertisement flags](https://github.com/grafana/loki/blob/v3.7.11/vendor/github.com/grafana/dskit/kv/memberlist/memberlist_client.go)

The role table reflects chart declarations, not a claim every optional target exists in appVersion 3.7.11. Newer optional modules require their intended images. No dependency version change, complete custom-image alias guarantee, DNS-SRV joining result, or ownership-transfer result is proposed as already verified.

No proposed edit has been applied to the target. No production file, public commit, branch, root README, or PR content changed. This report is local and uncommitted.

If accepted, update the design coherently and add the five test-only paths to its allowlist. Acceptance of design-text changes does not start production implementation, rewrite reviewed history, or publish a PR update.
