## Stage 8 verdict: revise before implementation

**One continuing Major architecture concern remains: the mandatory render cache.** The current reports’ other remedies can be addressed through bounded contract and wording changes; they do not justify another framework, configuration source, or migration subsystem.

Context is sufficient. No Blocker found. All mandatory readings are complete. This is a design assessment, not implementation approval.

### 1. Major — Remove the cache lifecycle unless a supported requirement justifies it

**Status:** Continuing `R2-S5-ZO-01`; unchanged target, not an implemented remedy.

**Target:** `loki-component-configuration.md`, “One generated artifact per active role: private render cache,” “Alternative 8,” and “5. Build the private cache in two stages,” especially lines 175–177, 468–472, and 675–716.

**Short quotes:**
> “A pure deterministic helper can also produce equal bytes on separate invocations.”

> “Cache entries have explicit building/ready state.”

**Impact:** The design requires mutable chart-instance state, initialization, recursion detection, request-order independence, shared-identity reuse, and sibling-dependency isolation. Much of the specialized test machinery exists to establish those cache-specific properties rather than the user-facing requirements of correct bytes, matching checksums, and independent roles.

Avoiding explicit rendered-result argument plumbing does not distinguish caching from the proposed pure-renderer alternative: both can preserve the existing `{ctx, roleId}` boundary.

**Simpler alternative and reuse:** Use one canonical deterministic renderer for generated content, called independently by the emitter and pod/checksum helpers. Retain copied inputs, normalized context, source-aware metadata, final encoding, contract validation, and independently decoded object-byte/hash assertions.

Existing starting-branch boundaries already provide suitable replacement points:

- `_helpers.tpl:437–452`: `loki.calculatedConfig` and `loki.componentConfig`.
- `_workload.tpl:90`: centralized invocation of `loki.podTemplate`.
- `_pod.tpl:16–21`: existing configuration-checksum selection.

Reuse those boundaries, not the old repeated-template semantics or mutation-prone merge implementation.

**Trade-offs:** Rendering repeats. Unsupported random/time/lookup/mutating expressions lose any accidental within-render agreement. That is consistent with the document’s supported deterministic-expression contract. If caching remains, its lifecycle tests remain necessary; deleting tests while retaining state is not the simplification.

**Evidence versus assumptions:** The target expressly recognizes deterministic rendering as correct and states no measured performance requirement. Starting-branch source confirms centralized render and pod boundaries. Comparative performance, achievable purity, and helper correctness were not tested. The recommendation is an architectural simplification, not proof that caching cannot work.

### 2. Major — Specify registry behavior without creating a second activation authority

**Status:** Continuing `R2-S6-01`; this stage refines its proposed remedy, not a new independent defect.

**Target:** `loki-component-configuration.md`, “4. Register roles once and preserve workload identity,” lines 606–608 and 639–667; UI contract at line 555.

**Short quote:**
> “supported mode predicate, enabled-value rule, dedicated-path condition if any, memberlist membership, and UI eligibility”

**Impact:** The identifier table does not supply these behavior-defining fields. An implementer must reconstruct the intended activation contract while simultaneously changing storage-dependent mode behavior. Different reconstructions could make workloads, emitted configuration objects, memberlist membership, and UI selection disagree.

The comprehension report correctly requests explicit behavior. However, expanding every role into repeated prose and maintaining separate activation implementations would create another source of drift.

**Simpler alternative and reuse:** Extend the existing authoritative role table with compact behavior categories and define each category once: mode/transition membership, enablement rule, dedicated-path gate, memberlist participation, and UI eligibility. Make workloads and emitters consume that same production descriptor authority.

Preserve suitable existing helper boundaries rather than adding a parallel activation system:

- `_helpers.tpl:92–107` contains current deployment-mode predicates.
- `_helpers.tpl:406–407` contains the dedicated ruler-query-path predicate.
- `_workload.tpl:24` contains the boolean-or-default-true rule.
- `_pod.tpl:242` explicitly lists current UI-eligible targets.

The existing storage condition in scalable/distributed predicates is intentionally being removed; reuse their boundaries and declared mode aliases, not their storage inference.

**Trade-offs:** A compact behavioral contract adds necessary specification work and some repetition with source. It avoids a generic predicate language or a large new abstraction. The document’s table should define expected behavior; production code should implement it once.

**Evidence versus assumptions:** The target’s table demonstrably omits the requested fields, and inspected source demonstrates existing concrete rules. I did not exhaustively reconstruct all 27 roles, so this report does not supply or certify their complete mapping.

### 3. Nit — Treat the dependency-fixture gap as conditional on the cache decision

**Status:** Continuing `R2-S5-ZO-02`.

**Target:** `loki-component-configuration.md`, “Actual dependency-context fixture,” lines 733–742.

**Short quote:**
> “not automatically discovered by current main-chart CI”

**Impact:** If the cache remains, a defining state-isolation property can regress without the normal main-chart check detecting it. Adding permanent manual instructions does not provide equivalent regression protection.

**Simpler alternative and trade-offs:** Resolve finding 1 first. A pure renderer removes cache-state isolation obligations, although ordinary subchart context correctness still needs coverage. If the stateful cache is retained, obtain approval for narrowly integrating the required fixture into existing automation rather than adding another runner or bespoke harness.

Automation expands the currently approved change boundary and incurs fixture setup cost. Neither this report nor the existing Nit authorizes that scope expansion.

**Evidence versus assumptions:** Manual-only enforcement is explicit in the target. CI discovery and fixture execution were not inspected or run; no claim is made that an existing generic discovery mechanism is available.

## Assessment of the current reports’ remedies

The remedies below are **proposals only**. The target still has the manifest hash reviewed by the preceding stages.

| Current proposal | Stage 8 assessment |
|---|---|
| Replace cache lifecycle with canonical deterministic rendering | Addresses the main structural complexity. Preserve byte checks and source isolation; do not merely remove tests. |
| Supply registry behavior | Necessary bounded clarification. Extend the existing authority instead of introducing a second registry or generic predicate framework. |
| Correct Overview and ownership-transition claims | Accept as text-only calibration. Describe specified contracts separately from missing evidence; call the transition “proposed” until verified. No new migration machinery is needed. |
| Consolidate null/cache explanations and clarify advertised-port risk | Accept as editorial simplification. Preserve the actual boundaries, alternatives, and verification gates. |
| Add escaping example and clarify scratch evidence | Add one before/input/output example. Label scratch results author-local and unverified here; durable evidence is optional unless independent inspectability is claimed. Do not add a new harness merely to distribute scratch evidence. |

The Overview concern appears as both `R2-S5-ZO-03` and `R2-S7-STY-01`; it should receive one correction, not two remediation tracks. The ownership wording issue `R2-S7-STY-02` is substantive claim calibration, but its simpler remedy is already adequately bounded in the critic report.

## Full-design assessment

- **Root problem:** The hard replacement, native maps, and removal of hidden storage/configuration builders directly address precedence complexity. Retaining those builders for reuse would undermine the design.
- **Boundaries:** External files as alternative sources, offline metadata validation, explicit ownership transition, and source-aware destination ports are coherent. No extra external-content inference layer is warranted.
- **Scope:** Kafka adaptation, storage changes, runtime configuration, and unrelated chart integrations remain appropriately separate. The broad role coverage follows the stated requirement; it is not speculative merely because there are 27 roles.
- **Altitude:** Implementation enumeration is appropriately placed in the Detailed Implementation Plan. Its detail is not itself a finding. The issue is unnecessary lifecycle machinery, not document length or helper enumeration.
- **Uncertainty:** Mixed-port SRV joining, defaults suitability, binary validity, and ownership/rollback procedures remain explicit gates. Author acceptance and agreement among reports do not discharge them.

## Read receipts and actual evidence

### Mandatory complete readings

| Material | Coverage |
|---|---|
| `/Users/al03160720/.apm/apm_modules/google/elephant-goldfish-model/agents/zoom_out.md` | Complete, lines 1–74 |
| `/Users/al03160720/.apm/apm_modules/google/elephant-goldfish-model/resources/document_standards/zoom-out-standard.md` | Complete, lines 1–60 |
| `loki-component-configuration.md` | Complete, lines 1–1076, consecutive bounded reads |
| Current run’s three reports | `zoom_out_report.md` 1–144; `comprehension_report.md` 1–52; `critic_report.md` 1–244, complete |
| Context controls | `baseline_reading_list.txt` 1–141 and `review_manifest.json` 1–224, complete |

Computed target SHA-256:

```text
eccdec6bdda685273ebec8ecffccda4a3bfc55027f33d62dd8c97a710be8672d
```

It matches the manifest. An initially shortened reading-list result was recovered with bounded reads; the initially rejected oversized manifest read was recovered in two bounded reads. No mandatory reading remains incomplete.

### Baseline and revision distinction

GitButler guidance was loaded before read-only version-control inspection.

| Role | Branch | Independently resolved revision |
|---|---|---|
| Intended implementation starting point | `opencode/loki-component-config` | `50bbcbec967fcb5bc47fc22f30d04860aa5288b9` |
| Intermediate downstream work | `opencode/loki-kafka-ingester` | `560fef01cba96039dfcd2f7c9853c1cbc04baf8a` |
| Actual cumulative checkout / HEAD | `opencode/loki-kafka-examples` | `37c0c0cdb971686d1bb3035dc4a5c07625ad043b` |

Actual baseline content used:

1. Complete authorized `discussion_summary.md`, lines 1–192.
2. Repository source searches for existing configuration, workload, deployment-mode, and dedicated-query helpers.
3. Explicit starting-revision reads of configuration emitters and selected `_helpers.tpl`, `_workload.tpl`, `_pod.tpl`, and dedicated ruler frontend excerpts.

Byte comparisons confirmed inspected checkout `_helpers.tpl`, `_pod.tpl`, `_workload.tpl`, and `config.yaml` match the starting revision. `component-config.yaml` and `Chart.yaml` differ. Downstream checkout additions were not treated as starting-branch replacement requirements.

The 141-entry baseline was **not exhaustively read**. Cached PR HTML was not read in this stage, and upstream claims were not independently revalidated.

### Isolation and incomplete verification

Only direct authorized reads, repository source searches, exact-file processing, and read-only revision inspection were used. No shared indexed retrieval, `ctx_search`, `ctx_resume`, session/history lookup, old-run report content, target snapshots, resolution reports, or `design_draft.md` was consulted. Status exposed unrelated filenames only; their contents were not opened.

No network, outside scratch reads, writes, builds/tests, installations, Git mutations, commits, or public actions occurred.

Replacement rendering, schema reproducibility, supported Helm behavior, exact generated bytes, cache feasibility, all-role parity, pinned-binary validity, SRV joining, ownership migration, rollout/rollback, and PVC preservation remain unverified. Scratch-result assertions remain reported evidence, not independently reproduced results.

**Next decision for the parent:** resolve the continuing cache Major before expanding cache-specific test infrastructure; preserve the other remedies as compact contract or wording corrections.

## Finding IDs

| ID | Finding | Severity |
|---|---|---|
| R2-S8-01 | Cache lifecycle simplicity concern | Major |
| R2-S8-02 | Missing registry behavior and one activation authority | Major |
| R2-S8-03 | Manual dependency-fixture regression gap | Nit |
