# Consolidated Re-audit: Loki Component Configuration Replacement

## Verdict

**Clarify the remaining design/implementation contracts before coding.** All five stages completed against the unchanged revised document. The canonical results contain **10 raw Major observations and 12 raw Nits**, consolidated into **8 Major actions and 6 Nits**. No reviewer reported a confirmed Blocker.

The feature-design critic passed its assigned standard. That is not an overall implementation-readiness pass: the final-stage reviewers identified concrete omitted source entry points and unresolved canary/ruler behavior. The simplicity reviewer also maintains the cache objection. Those are different assessments, not votes that cancel one another.

Two Major actions are claim/status calibration rather than new architectural choices. The cache action is a continuing simplicity judgment, not proof the cache cannot work. No user choice has been changed by this review.

## Scope and provenance

- Target: [loki-component-configuration.md](../../loki-component-configuration.md), 1,076 lines; preserved byte snapshot: [reviewed_target.md](reviewed_target.md). Snapshot repository-relative links retain their original root-relative interpretation.
- SHA-256: `eccdec6bdda685273ebec8ecffccda4a3bfc55027f33d62dd8c97a710be8672d`.
- FeatureRange 1–523; DetailedRange 524–1076.
- Actual starting code revision: `opencode/loki-component-config` at `50bbcbec967fcb5bc47fc22f30d04860aa5288b9`. The cumulative Kafka/example checkout was not substituted for it.
- No extra baseline files supplied. The linked workspace baseline and the two previously approved PR snapshots were used; the PR pages were reused cached snapshots, not newly fetched discussion.
- Ten canonical native reviewers completed required reading in new conversation sessions. They used direct file/source reads, not shared indexed retrieval. No old-run reports or resolution proposals were supplied to them. Stage 6 had no baseline; Stage 8 received only this run's three preceding reports.
- All 22 raw findings have a checked quote inside the stated target section in [citation_ledger.json](citation_ledger.json). Citation verification is not runtime proof.

## Stage results

| Stage | Results | Report |
|---|---|---|
| 5. Initial Zoom Out | Zoom Out: 1 Major/2 Nits; Catalyst: No false compromise detected | [zoom_out_report.md](zoom_out_report.md) |
| 6. Comprehension | 1 Major/1 Nit; both full paraphrases retained | [comprehension_report.md](comprehension_report.md) |
| 7. Feature critics | Design: pass/no findings; structural: 1 Nit; style: 2 Majors/3 Nits | [critic_report.md](critic_report.md) |
| 8. Intermediate Zoom Out | 2 Majors/1 Nit, continuing this run's earlier concerns | [intermediate_zoom_out_report.md](intermediate_zoom_out_report.md) |
| 9. Readiness | Readiness: 2 Majors; codebase: 2 Majors; style: 4 Nits | [implementation_readiness_report.md](implementation_readiness_report.md) |

## Major actions

### R2-M-01 — Adjudicate the cache lifecycle versus a pure renderer

**Citation:** [target](../../loki-component-configuration.md), **One generated artifact per active role: private render cache**.

> A pure deterministic helper can also produce equal bytes on separate invocations.

**Gap:** The updated rationale acknowledges deterministic re-rendering is correct, but a pure helper can use the same ctx/roleId boundary. The simplicity reviewers still find no supported capability or measured cost that requires mutable cache lifecycle and its special tests.

**Required resolution:** Choose a canonical pure renderer, provide a concrete supported requirement/measurement that warrants caching, or explicitly retain this as an accepted deviation from the simplicity recommendation. Do not claim the cache is impossible, and do not silently reverse the author choice. If retaining state, retain its lifecycle/isolation tests.

**Evidence/limits:** Architectural judgment grounded in the text and source boundaries; not a proved cache defect or benchmark result.

**Raw findings:** R2-S5-ZO-01, R2-S8-01

### R2-M-02 — Supply the registry behavior table, not just identity columns

**Citation:** [target](../../loki-component-configuration.md), **4. Register roles once and preserve workload identity**.

> supported mode predicate, enabled-value rule, dedicated-path condition if any, memberlist membership, and UI eligibility

**Gap:** The table gives 27 values-key/role-ID/target mappings but omits the required mode, enablement/default, dedicated-path, memberlist, and UI-eligibility behavior. Implementers still reconstruct observable activation while removing storage inference.

**Required resolution:** Extend the authoritative table with compact behavior categories and define categories once: mode/transition memberships, missing/null enablement rule, dedicated-path gates, memberlist/seed participation, and UI eligibility. Make production consumers use that same descriptor authority. Avoid a predicate language or parallel activation system.

**Evidence/limits:** The omitted columns/rules are visible in the target. Source helper boundaries were checked, but no reviewer supplied a complete reconstructed 27-role behavior map.

**Raw findings:** R2-S6-01, R2-S8-02

### R2-M-03 — Add monolithic autoscaler wrappers to the atomic cutover

**Citation:** [target](../../loki-component-configuration.md), **Monolithic replica contract**.

> Existing supported HPA or KEDA enabled

**Gap:** An enabled controller can be suppressed by old direct storage gates while the workload count is omitted. The generic workload/mode helper changes cannot remove an outer gate in an unlisted template.

**Required resolution:** Add templates/monolithic/hpa.yaml and templates/monolithic/so.yaml as Modify in Checkpoint B. Gate by the active monolithic descriptor and corresponding HPA/KEDA setting, not native or retired storage. Retain target names, min/max semantics, and mutual exclusion. Test controller presence together with workload replica omission for active/disabled cases.

**Evidence/limits:** Static source gates and missing inventory entries were checked at 50bbcbec967fcb5bc47fc22f30d04860aa5288b9. No render or controller execution was performed.

**Raw findings:** R2-S9-CB-01

### R2-M-04 — Add zero-count Bloom Service/ServiceAccount conversion paths

**Citation:** [target](../../loki-component-configuration.md), **4. Register roles once and preserve workload identity**.

> Activation means the workload manifest should exist, even at zero replicas.

**Gap:** Five existing outer entry-point gates can skip Services or requested accounts for declared zero-count workloads. The builder account is additionally gated by planner replicas rather than builder activation.

**Required resolution:** Add the five Bloom files listed below as Modify in Checkpoint B. Services follow their own active-role predicate plus existing service behavior; accounts follow their own active-role predicate and serviceAccount.create, independently of replica count. Builder account activation uses builder, not planner. Extend the planned activation suite for enabled-zero, disabled, and builder-without-planner cases.

**Evidence/limits:** Static gates and account-name/mount contracts were checked. Pod startup or service behavior was not executed.

**Raw findings:** R2-S9-CB-02

The seven omitted production entry points across R2-M-03/R2-M-04 are:

| Action | Exact path | Necessary change |
|---|---|---|
| Modify | `charts/loki/templates/monolithic/hpa.yaml` | Remove direct old storage gate; use active role plus HPA selection. |
| Modify | `charts/loki/templates/monolithic/so.yaml` | Remove direct old storage gate; use active role plus KEDA selection. |
| Modify | `charts/loki/templates/bloom-gateway/service.yaml` | Own role activation, not positive replicas. |
| Modify | `charts/loki/templates/bloom-gateway/serviceaccount.yaml` | Own role activation and requested account, not positive replicas. |
| Modify | `charts/loki/templates/bloom-planner/service.yaml` | Own role activation, not positive replicas. |
| Modify | `charts/loki/templates/bloom-planner/serviceaccount.yaml` | Own role activation and requested account, not positive replicas. |
| Modify | `charts/loki/templates/bloom-builder/serviceaccount.yaml` | Builder activation/account selection, not planner replicas. |

Adding these paths would expand the current 158-file inventory to 165 before any other justified additions. They directly consume the removed interface or conflicting activation rule; they are not unrelated refactors. No allowlist expansion has been applied by this review.

### R2-M-05 — Define the canary tenant default and post-coalescing behavior

**Citation:** [target](../../loki-component-configuration.md), **2. Freeze the concrete input contract**.

> Emit tenant identity when explicitly configured

**Gap:** The baseline default self-monitoring survives omitted user input, while the plan says emit identity when explicitly configured. Coalesced values cannot identify whether a user explicitly supplied the default.

**Required resolution:** Select the literal default and express emission as a post-coalescing rule, not provenance. State outcomes for omitted, nonempty, empty/null, and bearer-token cases. Update the default-tenant assertion and migration guide for any chosen default change. Do not build provenance detection just to distinguish equal values.

**Evidence/limits:** The baseline value and canary test expectation were source-checked. No canary/gateway scenario ran; sending the old default is not asserted to break a deployment.

**Raw findings:** R2-S9-IR-01

### R2-M-06 — Define the dedicated-ruler agreement boundary

**Citation:** [target](../../loki-component-configuration.md), **3. Supply only the selected visible wiring defaults**.

> generated native evaluation settings must explicitly match the selected topology

**Gap:** The removed builder used to insert remote evaluation and its query-frontend address. The new wording requires native/topology agreement without deciding what is checked, or by whom.

**Required resolution:** Choose either a precise render-enforced rule or an operator-owned application rule. For render enforcement, define fields, omissions, expected destination, comparison policy and errors. For operator ownership, explicitly say Helm does not enforce agreement and provide exact native fixture values plus binary/runtime gates. Test omitted evaluation, local mode, another frontend, and equivalent DNS spellings according to that boundary.

**Evidence/limits:** Old injected fields and frontend address helper were checked. This is a missing contract, not a demand to implement DNS equivalence or full Loki semantics in Helm.

**Raw findings:** R2-S9-IR-02

### R2-M-07 — Calibrate the ownership-transition support claim

**Citation:** [target](../../loki-component-configuration.md), **Generated-to-external ownership transition**.

> use this supported transition

**Gap:** The new procedure is introduced as a supported transition and later requires verification before it is claimed supported. The workflow is specified, but not operationally verified.

**Required resolution:** Call it the proposed or selected transition procedure pending verification. Keep the upgrade/rollback gate; after successful evidence, update the support claim and evidence together. No new migration subsystem or ownership automation is needed.

**Evidence/limits:** The contradictory support wording is verified in the target. The report does not assert that the proposed migration procedure is unsafe or that an upgrade was tested.

**Raw findings:** R2-S7-STY-02

### R2-M-08 — Distinguish specified contracts from outstanding evidence in Overview

**Citation:** [target](../../loki-component-configuration.md), **Overview**.

> The exact defaults inventory

**Gap:** The Overview still lists details to be resolved in the implementation plan even though later text specifies many of them. A reader cannot separate intended contracts from implementation evidence still missing.

**Required resolution:** Replace the stale list with one current statement: the detailed plan specifies selected contracts; implementation and the listed toolchain/runtime gates remain. Keep genuinely unresolved contract items explicit, such as the registry behavior and canary/ruler decisions in this report. Do not mark the design runtime-verified.

**Evidence/limits:** Text-only calibration. Zoom Out graded this Nit and style graded it Major; the consolidated action retains the higher reported priority without treating duplicate observations as separate defects.

**Raw findings:** R2-S5-ZO-03, R2-S7-STY-01

## Nits and bounded follow-up

### R2-N-01 — Automate or explicitly accept the conditional cache-fixture regression gap

**Citation:** [target](../../loki-component-configuration.md), **Actual dependency-context fixture**: “not automatically discovered by current main-chart CI”.

Resolve cache policy first. If state remains, obtain approval for narrow integration into existing automation, or explicitly accept the manual regression gap. This review does not authorize changing CI or restoring the excluded runner.

**Raw findings:** R2-S5-ZO-02, R2-S8-03

### R2-N-02 — Make experiment evidence portable or label it author-local

**Citation:** [target](../../loki-component-configuration.md), **Null behavior: experiment and author decision**: “Evidence is retained at”.

Use a durable non-sensitive artifact/attachment if independent inspectability is required; otherwise identify scratch paths as local and the table as the distributed evidence summary. No new harness is required just to preserve old scratch output.

**Raw findings:** R2-S7-STR-01

### R2-N-03 — Add one expression-escaping before/input/output example

**Citation:** [target](../../loki-component-configuration.md), **12. Publication and downstream handoff**: “must be escaped once for the new Helm map”.

Show the literal value the file must retain, the escaped native-map input, and exact generated output. Do not imply unrelated rule-file processing has changed.

**Raw findings:** R2-S6-02

### R2-N-04 — Consolidate repeated normative contracts

**Citation:** [target](../../loki-component-configuration.md), **Internal helper contracts**: “takes a dictionary containing ctx and roleId”.

Keep one rule for null handling, one comparison under alternatives, one helper/record definition, one replica migration warning, and one argument parsing description. Retain driver-specific steps, path boundaries, and decision-relevant verification gates.

**Raw findings:** R2-S7-STY-03, R2-S7-STY-04, R2-S9-STY-01, R2-S9-STY-02, R2-S9-STY-03

### R2-N-05 — Name the advertised-port alternative failure mechanism precisely

**Citation:** [target](../../loki-component-configuration.md), **12. Require a second native value for the advertised memberlist port**: “a failed deployment”.

Clarify inconsistent advertisement and, where the rejected alternative includes an equality validator, the resulting configuration-validation error. Avoid wording that implies every mismatch necessarily causes the same runtime outcome.

**Raw findings:** R2-S7-STY-05

### R2-N-06 — Correct the label-test inventory description

**Citation:** [target](../../loki-component-configuration.md), **9. Replace consumers and migrate tests together**: “headless service annotation overrides”.

Change the headless_label_overrides_test.yaml row to label overrides; retain the exact file and coverage requirement.

**Raw findings:** R2-S9-STY-04

## What improved, and what this does not establish

This run explicitly recognized the generated/external separation, ownership-transition procedure, credential guidance, identity table, direct count contract, checkpoints, and test-driver definitions. Readiness did not reopen the old lack of count semantics or stable checkpoints. Codebase verification confirmed the extraObjects facility, chart ignore boundary, and parameterized nested-test command.

That is not an exhaustive closure certificate for the first report. The new behavior-table request is deeper than the prior suffix ambiguity: identifiers are now supplied, but the activation/eligibility columns are not. The autoscaler/Bloom omissions are concrete consumers outside the revised allowlist. Canary defaults and dedicated-ruler agreement still need selected outcomes. The cache objection was not settled by narrowing its rationale.

The previous resolution's “11 applied” records accepted text edits, not an independent pass. Reported scratch tests establish only the claimed probe mechanism scope and were not reproduced in this review. No production implementation, new Helm tests, binary checks, controller behavior, SRV joining, ownership migration, rollout, rollback, or PVC retention was executed here.

## Suggested resolution order

1. Decide whether to retain the stateful content cache despite the simplicity objection or replace it with deterministic rendering. Do not remove required state tests while retaining state.
2. Fill the compact registry behavior contract and add the seven direct resource consumers to the atomic cutover. Keep one production activation authority, not a second framework.
3. Select concrete canary default/emission and ruler agreement rules. These are new expected outcomes, not additional test commands alone.
4. Correct Overview/support wording and the bounded Nits in place, without introducing more clarification layers or claiming unperformed verification.

## Raw-finding traceability

| Raw ID | Source report | Consolidated action |
|---|---|---|
| R2-S5-ZO-01 | [zoom_out_report.md](zoom_out_report.md) | R2-M-01 |
| R2-S5-ZO-02 | [zoom_out_report.md](zoom_out_report.md) | R2-N-01 |
| R2-S5-ZO-03 | [zoom_out_report.md](zoom_out_report.md) | R2-M-08 |
| R2-S6-01 | [comprehension_report.md](comprehension_report.md) | R2-M-02 |
| R2-S6-02 | [comprehension_report.md](comprehension_report.md) | R2-N-03 |
| R2-S7-STR-01 | [critic_report.md](critic_report.md) | R2-N-02 |
| R2-S7-STY-01 | [critic_report.md](critic_report.md) | R2-M-08 |
| R2-S7-STY-02 | [critic_report.md](critic_report.md) | R2-M-07 |
| R2-S7-STY-03 | [critic_report.md](critic_report.md) | R2-N-04 |
| R2-S7-STY-04 | [critic_report.md](critic_report.md) | R2-N-04 |
| R2-S7-STY-05 | [critic_report.md](critic_report.md) | R2-N-05 |
| R2-S8-01 | [intermediate_zoom_out_report.md](intermediate_zoom_out_report.md) | R2-M-01 |
| R2-S8-02 | [intermediate_zoom_out_report.md](intermediate_zoom_out_report.md) | R2-M-02 |
| R2-S8-03 | [intermediate_zoom_out_report.md](intermediate_zoom_out_report.md) | R2-N-01 |
| R2-S9-IR-01 | [implementation_readiness_report.md](implementation_readiness_report.md) | R2-M-05 |
| R2-S9-IR-02 | [implementation_readiness_report.md](implementation_readiness_report.md) | R2-M-06 |
| R2-S9-CB-01 | [implementation_readiness_report.md](implementation_readiness_report.md) | R2-M-03 |
| R2-S9-CB-02 | [implementation_readiness_report.md](implementation_readiness_report.md) | R2-M-04 |
| R2-S9-STY-01 | [implementation_readiness_report.md](implementation_readiness_report.md) | R2-N-04 |
| R2-S9-STY-02 | [implementation_readiness_report.md](implementation_readiness_report.md) | R2-N-04 |
| R2-S9-STY-03 | [implementation_readiness_report.md](implementation_readiness_report.md) | R2-N-04 |
| R2-S9-STY-04 | [implementation_readiness_report.md](implementation_readiness_report.md) | R2-N-06 |

## Completeness and handoff

- Required reviewers failed/not run: **none**. No isolation retry was needed in this run. Required persona/standard/target receipts are retained in the raw and combined stage reports; optional baseline coverage was targeted, not 141 complete source audits.
- Native tooling starts fresh conversation contexts. Exclusion of inherited host/project instructions is not independently demonstrated, and the host does not expose a complete independent trace for each declared read.
- This report's priorities consolidate overlapping observations. No Major is silently dismissed because another reviewer passed a different rubric, and no source claim is converted into runtime evidence.
- The target, production files, branches, commits, root README, and PR remain unchanged by the re-audit. All reports remain local and uncommitted. No remediation is authorized or applied by this review.

Review the Major actions before implementation. Any subsequent resolution should update the normative contracts and exact allowlist, preserve this run's snapshot/provenance, and distinguish author acceptance from independent verification.
