**Return the plan for clarification before implementation: 3 Major findings prevent an implementation-readiness pass.** No Blocker or Nit findings.

The selected architecture is substantially specified. The remaining issues concern an uncovered argument input, observable replica behavior, and the absence of stable implementation checkpoints—not a request to reconsider the approved configuration architecture.

## Major 1 — Reserved-argument validation omits a retained user-controlled argument source

**Target:** `loki-component-configuration.md`  
**Sections:** “2. Freeze the concrete input contract” and “8. Make chart-owned arguments explicit”  
**Lines:** 552, 635–639, 802  
**Short quotes:**
> “Move CLI-only logline feature controls from `loki.logline` to root `logline`, preserving their shape and argument semantics.”

> “Check global, default and component extra-argument arrays…”

**Implementation failure / decision required**

The retained logline interface includes its own `extraArgs` array. It is not one of the three arrays enumerated for reserved-argument validation.

On the actual starting branch, logline arguments are concatenated into workload-specific `$args`, separately from global/default/component arguments. Consequently, an implementation following the enumerated validation sources can still accept, for example:

```yaml
logline:
  extraArgs:
    - -server.http-listen-port=9999
```

That would bypass the source-aware port contract. The same route can replace other chart-owned arguments. The implementer must independently decide whether to validate this array, restrict its accepted contents, or alter its existing semantics.

The reserved set is also unfinished: “known wiring-sensitive … arguments” is a category, not an exact list. The cross-referenced technical contract explicitly requires recording the exact reserved list before implementation.

**Evidence checked**

At `opencode/loki-component-config`, revision `50bbcbec967fcb5bc47fc22f30d04860aa5288b9`:

- `charts/loki/values.yaml:865–882` defines `loki.logline.extraArgs`.
- `templates/logline-compactor/workload.yaml:6`, `logline-index-builder/workload.yaml:6`, and `logline-scheduler/workload.yaml:6` concatenate that array into workload arguments.
- `templates/querier/workload.yaml:12` and `query-frontend/workload.yaml:5` do likewise for logline querying.
- `templates/_pod.tpl:244–248` emits workload `$args` separately from the three enumerated extra-argument arrays.
- FeatureRange lines 361–367 require the exact reserved-flag inventory.

**Unverified**

No argument parser, Loki binary, or rendered workload was executed.

**Concrete clarification needed**

Document the complete reserved flag names and the complete set of user-controlled argument inputs subject to validation, explicitly including the disposition of `logline.extraArgs`. Distinguish user-provided arguments inside workload `$args` from legitimate chart-generated topology/lifecycle arguments. Add corresponding rejection cases to the planned argument tests.

## Major 2 — Removing storage-derived behavior leaves monolithic replica semantics unspecified

**Target:** `loki-component-configuration.md`  
**Sections:** “4. Register roles once and preserve workload identity” and “9. Replace consumers and migrate tests together”  
**Lines:** 589–591, 658, 662, 767, 794  
**Short quotes:**
> “Replace storage-derived mode activation with explicit topology…”

> “Keep … lifecycle semantics unchanged unless the configuration mount itself needs to change.”

**Implementation failure / decision required**

The starting branch derives not only *activation* but also the monolithic workload’s emitted replica count from the removed storage interface.

`loki.monolithicReplicas` starts at one and accepts `singleBinary.replicas > 1` only when the old storage helper reports object storage. The new contract removes that storage input and prohibits reconstructing storage semantics from native configuration or opaque external files.

The plan therefore leaves the implementer to choose observable behavior:

- Honor the declared replica count directly;
- Retain some clamp or rejection rule;
- Introduce a replacement control.

Those choices affect actual pod counts, including the treatment of zero. Preserving workload identity and testing zero-replica activation do not specify the emitted `spec.replicas` policy.

**Evidence checked**

At the actual starting revision:

- `charts/loki/templates/_helpers.tpl:1179–1185` implements the storage-dependent replica calculation.
- `charts/loki/templates/_workload.tpl:57–58` calls it when emitting monolithic `spec.replicas`.
- `charts/loki/templates/validate.yaml:9–18` also contains storage-dependent monolithic replica checks.
- `charts/loki/tests/monolithic/statefulset_test.yaml:53–67` explicitly tests the default count and the object-storage-dependent multi-replica behavior.
- `charts/loki/tests/workload_replicas_test.yaml:30–36` tests null replica omission.

**Unverified**

No manifests were rendered. This finding follows from the existing helper and its callers.

**Concrete clarification needed**

Specify the replacement monolithic replica rule for omitted/default, zero, positive, and null values, plus autoscaling/KEDA omission behavior. State explicitly which old storage-dependent clamps and validations are removed, and name the resulting assertions in the existing replica tests.

This does **not** require rediscovering storage validity. The plan should select the workload-count behavior while leaving application/storage suitability to the already chosen validation boundary.

## Major 3 — The sequence has no stable, testable implementation checkpoints

**Target:** `loki-component-configuration.md`  
**Sections:** “2. Freeze the concrete input contract,” “9. Replace consumers and migrate tests together,” and “11. Verification and stop conditions”  
**Lines:** 543–554, 643–647, 813–821  
**Short quotes:**
> “There is no parallel old/new compatibility path.”

> “Each row is part of this one implementation sequence…”

**Implementation failure / decision required**

The standard requires logical incremental phases, each leaving a stable, buildable, testable codebase. The document provides numbered implementation topics and a comprehensive final verification list, but no phase boundaries or checkpoint acceptance conditions.

Taken as an execution order, it removes old inputs/defaults before replacing their dependent consumers. Tests and fixtures are migrated later, and verification appears after the integrated changes. That does not establish where an implementer can stop with a functioning chart.

The implementer must design the integration sequence: which helpers can be introduced without changing behavior, which schema/default/emitter/consumer/test changes must switch atomically, and which checks establish each stable checkpoint.

This is especially important because the approved plan disallows a user-facing compatibility toggle. That decision should remain intact; it does not eliminate the need for an internal implementation sequence.

**Evidence checked**

- Read the complete active range, including the closed file inventory and verification section.
- No incremental phase/checkpoint definitions occur in that range.
- The starting branch’s `validate.yaml` rejects nonempty root `config`, while the old renderer and workloads depend on the values being removed.
- The standard’s “Phasing & Checkpoints” requirement expressly requires stable, buildable, testable phases.

**Unverified**

No intermediate implementation exists to assess, and no build/test commands were run.

**Concrete clarification needed**

Partition the work into named checkpoints. For each, state:

1. The bounded file/change group;
2. Whether existing behavior remains active or the coordinated replacement occurs;
3. The checks required before proceeding.

Identify the atomic cutover group so an implementer does not independently invent a temporary compatibility mechanism or leave an untestable intermediate checkpoint.

## Verification gates—not additional missing design decisions

The following remain legitimate implementation/release evidence gates. Their unperformed status is **not**, by itself, an implementation-readiness finding:

- **Renderer/toolchain gates:** overwrite-merge empty-value behavior, cache reuse/isolation, exact decoded bytes and checksums, schema reproducibility.
- **Application validation gates:** complete native fixtures validated using the intended binary, target, environment, and mounted files.
- **Runtime gates:** memberlist SRV joining with mixed ports, listener/client reachability, rollout behavior, runtime reloads, external-content rotation, and upgrade/rollback with retained PVCs.

The document correctly distinguishes these checks from successful Helm rendering and directs failures back to the author rather than authorizing architectural workarounds. I did not treat the approved cache, generated/external port policy, preserved naming convention, null policy, or standard-protocol choice as undecided architecture.

## Read receipts and provenance

**Mandatory readings completed**

- Persona: `/Users/al03160720/.apm/apm_modules/google/elephant-goldfish-model/agents/implementation_readiness.md` — **all 62 lines**.
- Standard: `/Users/al03160720/.apm/apm_modules/google/elephant-goldfish-model/resources/document_standards/implementation-readiness-standard.md` — **all 37 lines**.
- Target: `/Users/al03160720/oss/grafana-helm-charts/loki-component-configuration.md` — **complete DetailedRange 531–874**, inclusive.
- FeatureRange was consulted selectively for the explicit source, rendering, argument, port/path, and validation contracts; it was not reviewed as a separate feature-design task.

**Actual baseline inspected**

- Starting branch: `opencode/loki-component-config`.
- Resolved revision: **`50bbcbec967fcb5bc47fc22f30d04860aa5288b9`**.
- Commit subject: `feat: introduce per component structured config`.
- Code evidence came from read-only Git object inspection at that revision—not the cumulative checkout.
- `review_context/baseline_reading_list.txt` contains **141 paths**: 138 chart paths, the selected discussion summary, and two cached PR pages. All 138 chart paths exist at the starting revision. They were traversed for relevant source references and test inventories; focused source passages supporting the findings were inspected directly.
- Permitted `discussion_summary.md` and cached PR pages were consulted as baseline context, not as implementation or runtime proof.

**Manifest match**

The target’s computed SHA-256 matches `review_context/review_manifest.json`:

```text
637d67d7c6022609cd953d4645b6907ef5955bb3c87dce303ac5eeead68053dc
```

## Limitations

This was a single-pass, read-only document/source review. Baseline source traversal was targeted, not a claim of exhaustive line-by-line review of every chart file or cached HTML page. No prior stage reports, raw reviewer files, `design_draft.md`, conversation/session history, or memory were consulted.

No builds, tests, installs, network requests, file writes, Git mutations, commits, or public actions were performed.

**Next action for the parent:** obtain explicit resolutions for the argument-source policy, monolithic replica rule, and checkpoint sequence before marking Stage 9 implementation-ready.
