# Stage 9: Revised Implementation Readiness

**Verdict: clarify before coding.** Readiness returned 2 Majors, codebase details 2 Majors, and style 4 Nits. No Blocker was reported. All three required readings are complete. These are document/source findings, not results from rendering or running a replacement.

Target: repository-root loki-component-configuration.md, DetailedRange 524–1076, unchanged hash eccdec6bdda685273ebec8ecffccda4a3bfc55027f33d62dd8c97a710be8672d.

## Finding IDs

| ID | Reviewer | Severity | Finding |
|---|---|---|---|
| R2-S9-IR-01 | Readiness | Major | Canary default tenant and post-coalescing emission behavior need a literal rule. |
| R2-S9-IR-02 | Readiness | Major | Dedicated-ruler native/topology agreement needs an enforcement boundary. |
| R2-S9-CB-01 | Codebase | Major | Monolithic HPA/ScaledObject wrappers remain storage-dependent and unlisted. |
| R2-S9-CB-02 | Codebase | Major | Five Bloom Service/ServiceAccount entry points conflict with the zero-count activation contract. |
| R2-S9-STY-01 | Style | Nit | Internal helper and artifact definitions are duplicated. |
| R2-S9-STY-02 | Style | Nit | Replica migration guidance is duplicated. |
| R2-S9-STY-03 | Style | Nit | Argument normalization instructions are duplicated. |
| R2-S9-STY-04 | Style | Nit | Label-test inventory row describes annotations. |

## Full readiness report

## Stage 9 verdict: clarify two implementation contracts before coding

**Findings: 2 Major; no Blocker or Nit findings reported.** The active range was read completely. This is a document-readiness assessment, not verification of the future implementation.

### 1. Major — Canary tenant default and “explicitly configured” behavior are not reconciled

**Target:** `loki-component-configuration.md`, **“### 2. Freeze the concrete input contract”**, line 557.

> “Keep canary tenant identity at `lokiCanary.tenant.name`.”  
> “Emit tenant identity when explicitly configured, independently of native Loki `auth_enabled`.”

**Implementation obstacle**

The starting chart already defaults `lokiCanary.tenant.name` to `"self-monitoring"`. The plan specifies empty defaults for the new basic-auth fields but does not specify whether to retain or remove the existing tenant-name default.

Consequently, the implementer must choose between observably different behaviors:

1. Preserve the default and emit `-tenant-id=self-monitoring` whenever the resulting value is nonempty, including when the user supplied no tenant setting.
2. Change the tenant-name default to empty and emit the flag only when a nonempty identity is supplied.
3. Attempt to distinguish user-supplied values from chart defaults, introducing a provenance mechanism not specified by this plan.

The phrase “explicitly configured” does not decide this. Ordinary coalesced `.Values` cannot establish whether the user explicitly supplied a value equal to the chart default.

**Actual evidence**

At starting revision `50bbcbec967fcb5bc47fc22f30d04860aa5288b9`:

- `charts/loki/values.yaml:1131–1136` defaults the tenant name to `"self-monitoring"` and the old password to null.
- `charts/loki/templates/loki-canary/daemonset.yaml:76–82` currently gates tenant and basic-auth arguments on `loki.auth_enabled`.
- `charts/loki/tests/canary/bearer_token_test.yaml:13–25` expects `-tenant-id=self-monitoring` without explicitly setting the tenant name.

Removing the application-auth inference is a decided change. The replacement’s omitted-input behavior is not comparably explicit.

**Unverified assumptions**

I did not run canary or gateway tests. This finding does not assert that sending the default tenant breaks a particular deployment.

**Actionable clarification**

State the new literal default for `lokiCanary.tenant.name` and define “explicitly configured” as an implementable post-coalescing condition. Specify expected arguments for:

- Omitted tenant name.
- Explicit nonempty name.
- Empty or null name.
- Those cases with bearer authentication enabled.

Record the intended change to the existing default-tenant assertion and describe any default behavior change in the migration guide.

### 2. Major — Dedicated-ruler native/topology agreement lacks an acceptance rule

**Target:** `loki-component-configuration.md`, **“### 3. Supply only the selected visible wiring defaults”**, line 600.

> “generated native evaluation settings must explicitly match the selected topology”

Related scopes are **“### 9. Replace consumers and migrate tests together”**, the dedicated-ruler fixture/test rows, and **“### 11. Verification and stop conditions”**, lines 1008–1010.

**Implementation obstacle**

The plan removes the hidden ruler configuration builder and requires explicit native settings, but “match the selected topology” does not define either:

- The exact generated-native fields and values required for a dedicated ruler path; or
- Whether agreement is enforced during rendering or is solely an operator/binary/runtime obligation.

This distinction affects production validation, not merely example wording. For example, with `ruler.remoteEvaluationDedicatedQueryPath` enabled, the plan does not settle what Helm should do when the generated ruler map:

- Omits `ruler.evaluation`.
- Explicitly selects local evaluation.
- Selects remote evaluation but points at another frontend.
- Uses an equivalent, differently spelled DNS address.

An engineer must otherwise decide whether to accept, reject, or merely document these cases, and how to compare addresses.

**Actual evidence**

At starting revision `50bbcbec967fcb5bc47fc22f30d04860aa5288b9`:

- `charts/loki/templates/_helpers.tpl:406–408` defines the dedicated-path activation gate.
- `_helpers.tpl:411–422` currently inserts:
  - `ruler.evaluation.mode: remote`
  - `ruler.evaluation.query_frontend.address: dns:///<ruler frontend address>`
- `_helpers.tpl:1005–1007` defines the existing ruler-query-frontend address.
- `charts/loki/templates/ruler-query-frontend/workload.yaml:1–13` creates a dedicated query frontend with its own scheduler argument and executable target.

The plan explicitly removes automatic application insertion. Its explicit native-field acceptance table at lines 817–826 does not provide a ruler evaluation rule. The earlier contract search did not locate a concrete dedicated-evaluation acceptance rule resolving this wording.

**Unverified assumptions**

I did not validate ruler behavior against a Loki binary. I am not asserting that Helm must enforce application-level endpoint equivalence. The missing decision is whether it should enforce anything here, and exactly what.

**Actionable clarification**

Choose and document one boundary:

- **Render-enforced contract:** list the exact fields, allowed omissions, expected destination, address comparison policy, and errors; or
- **Operator-owned application contract:** explicitly state that Helm does not enforce evaluation/topology agreement, then prescribe the required native fixture/example values and the binary/runtime checks that establish agreement.

Add concrete assertions to `charts/loki/tests/ruler/dedicated_query_path_test.yaml` for the selected boundary, including at least omitted evaluation settings and an explicitly conflicting evaluation mode.

## Standard assessment

| Requirement | Assessment |
|---|---|
| Exact file boundary | A concrete create/modify/delete inventory is present, including the five dependency-context fixture paths. I did not exhaustively establish its completeness against every baseline file. |
| Actionable implementation contracts | Substantially specified: source precedence, merge semantics, artifact interface, role identities, byte/checksum behavior, ports, reserved flags, and monolithic replica behavior. The two decisions above remain open. |
| Stable, testable checkpoints | Checkpoints A/B/C explicitly keep preparation inactive and require atomic public cutover. No separate checkpoint failure is established by this review. |
| Specific test plan | Extensive cases and concrete cache drivers are provided. The findings require additional expected outcomes, not merely additional commands. |
| Planned verification versus missing design | Outstanding schema, binary, dependency-context, ownership-transition, SRV, and staging results are **not** treated as findings merely because they have not run. |

## Reading and provenance receipts

### Complete mandatory target/persona/standard reading

- **Persona:** `/Users/al03160720/.apm/apm_modules/google/elephant-goldfish-model/agents/implementation_readiness.md`, **all 62 lines**, including REVIEW instructions and output requirements.
- **Standard:** `/Users/al03160720/.apm/apm_modules/google/elephant-goldfish-model/resources/document_standards/implementation-readiness-standard.md`, **all 37 lines**.
- **Active target:** `/Users/al03160720/oss/grafana-helm-charts/loki-component-configuration.md`, **every line 524–1076 inclusive**, 553 lines.
- **Target receipt:** 1,076 total lines; SHA-256  
  `eccdec6bdda685273ebec8ecffccda4a3bfc55027f33d62dd8c97a710be8672d`, matching the manifest.
- **Context/provenance:** complete 141-line `baseline_reading_list.txt`; complete 226-line `review_manifest.json`; complete 192-line selected `discussion_summary.md`.

Earlier target material was consulted only for the detailed plan’s source, merge, cache, defaults, UI, dedicated-ruler, and command-contract cross-references. It was not separately feature-critiqued.

### Actual code baseline used

GitButler guidance was loaded before revision inspection. The explicit starting branch `opencode/loki-component-config` resolved locally to:

`50bbcbec967fcb5bc47fc22f30d04860aa5288b9`

Code evidence came from explicit `git show <that-sha>:<file>` reads, not assumed cumulative checkout contents. Relevant inspected files included:

- Chart metadata, values, shared helpers, validation, config emitters, pod/workload helpers.
- Monolithic, backend, table-manager, ruler, and dedicated ruler-query-frontend workload entry points.
- Memberlist Service, canary DaemonSet, and canary bearer-token tests.
- Primary monolithic-filesystem, monolithic-S3, and SSD CI fixtures.

### Cached external baseline

Only current-run cached pages were consulted; no network was used:

| Cache | Verified SHA-256 |
|---|---|
| `review_context/reaudit-eccdec6b/context/pr-1105.html` | `06ec5af241ad4b29b8f94d63db51113294a1dedd8186ae4be35ad8adfc960441` |
| `review_context/reaudit-eccdec6b/context/pr-186.html` | `ca6aa29d8b15cea78796bd05365d9e799436925049e865bedc17ee89ff9d711a` |

Targeted page extraction confirmed the upstream request against adding another configuration layer and discussion of a breaking replacement. It did not establish upstream approval of this design.

## Isolation and coverage limits

- No `ctx_search`, `ctx_resume`, shared indexed retrieval, previous reports, original snapshots, resolution artifacts, `design_draft.md`, history inspection, or outside scratch evidence was used.
- No network, repository edits, builds, tests, installations, Git mutations, commits, or public actions were performed.
- The target’s accepted/resolved labels were not used as pass evidence.
- **The entire 141-entry baseline corpus was not read file-by-file.** Baseline code inspection was selective and relevant to the contracts above. This report therefore does **not** certify an exhaustive consumer/file-allowlist audit; if every listed baseline file is mandatory for the parent’s Stage 9 gate, that coverage remains incomplete rather than clean.

**Next action:** resolve the canary omitted-input behavior first, then specify the dedicated-ruler validation boundary.


## Full codebase report

**Revise the implementation allowlist before coding: targeted source verification found 2 Major gaps.** The plan cannot yet pass the zero-decision implementation-readiness standard.

## Findings

### 1. Major — Monolithic autoscaling entry points still depend on the removed storage builder

**Target:** `loki-component-configuration.md` — §4, Monolithic replica contract; §9 file inventory; §10 unchanged integrations.

**Short quotes:**
- Lines 623–624: “Existing supported HPA or KEDA enabled | Omit workload count” and “Keep the existing mutual-exclusion error.”
- Line 999: “The same applies to unrelated ServiceAccount, HPA/KEDA … templates unless a test identifies a required configuration-contract change.”

**Actual source evidence**

Starting branch `opencode/loki-component-config`, resolved revision **`50bbcbec967fcb5bc47fc22f30d04860aa5288b9`**:

- `charts/loki/templates/monolithic/hpa.yaml:1–5`:
  ```gotemplate
  {{- $isMonolithic := eq (include "loki.deployment.isMonolithic" .) "true" -}}
  {{- $usingObjectStorage := eq (include "loki.isUsingObjectStorage" .) "true" }}
  {{- if and $isMonolithic $usingObjectStorage }}
  ...
  {{- include "loki.hpa" ... }}
  ```
- `charts/loki/templates/monolithic/so.yaml:1–5` has the identical storage-dependent outer gate before calling `loki.keda`.
- `charts/loki/templates/_helpers.tpl:552–554` implements `loki.isUsingObjectStorage` by reading `.Values.loki.storage.type`.
- `charts/loki/templates/_workload.tpl:57–59` omits `spec.replicas` whenever either autoscaler is enabled.
- Neither monolithic autoscaling entry-point file appears in the intended Modify inventory.

**Discrepancy and consequence**

The replacement removes `loki.storage` and its storage-derived behavior, but the plan leaves two direct consumers of that removed interface outside its atomic replacement group. Updating `_workload.tpl`, `validate.yaml`, and the deployment-mode helpers does not remove their explicit outer storage gates.

Following the listed edits can therefore leave rendering dependent on a removed value/helper, or suppress an enabled autoscaler while still omitting the workload replica count. The latter would hand replica defaulting to Kubernetes without producing the requested controller.

This is not an unrelated autoscaling refactor: these files directly consume the configuration interface being removed.

**Concrete correction**

Add these exact files as **Modify**, in Checkpoint B:

- `charts/loki/templates/monolithic/hpa.yaml`
- `charts/loki/templates/monolithic/so.yaml`

Specify that controller emission uses the canonical active monolithic descriptor and its corresponding autoscaling-enabled setting, without inspecting native or retired storage configuration. Retain the existing controller target name, min/max behavior, and HPA/KEDA mutual exclusion.

Assign explicit tests to a listed test file for active/disabled monolithic roles, HPA emission, KEDA emission, workload-count omission, and simultaneous-controller rejection using complete native fixtures.

**Verification limits**

Established by static inspection of the pinned branch. No rendering or controller execution was performed; the exact post-edit failure mode depends on how the implementer removes or retains the old helper.

---

### 2. Major — Zero-replica activation conversion omits Bloom Service and ServiceAccount entry points

**Target:** `loki-component-configuration.md` — §4 role activation; §9 file inventory; §10 unchanged integrations.

**Short quotes:**
- Line 608: “Activation means the workload manifest should exist, even at zero replicas.”
- Line 610: “Use the same canonical predicates in the main-config emitter and workload entry points.”
- Line 832: “The table below is the complete intended file-change list.”
- Line 999 treats unrelated ServiceAccount templates as verification-only.

**Actual source evidence**

At **`50bbcbec967fcb5bc47fc22f30d04860aa5288b9`**:

| Source | Existing outer condition |
|---|---|
| `charts/loki/templates/bloom-gateway/service.yaml:1–3` | Distributed mode **and `bloomGateway.replicas > 0`** |
| `charts/loki/templates/bloom-gateway/serviceaccount.yaml:1–3` | Distributed mode **and `bloomGateway.replicas > 0`** |
| `charts/loki/templates/bloom-planner/service.yaml:1–3` | Distributed mode **and `bloomPlanner.replicas > 0`** |
| `charts/loki/templates/bloom-planner/serviceaccount.yaml:1–3` | Distributed mode **and `bloomPlanner.replicas > 0`** |
| `charts/loki/templates/bloom-builder/serviceaccount.yaml:1–3` | Distributed mode **and `bloomPlanner.replicas > 0`**, even though it emits the builder account |

Additional relevant contracts:

- `_service.tpl:5–19` checks component/service enablement only **after** its caller invokes it; it cannot override these skipped outer branches.
- `_helpers.tpl:166–177` selects a role-specific account name when that component’s `serviceAccount.create` is true.
- `_pod.tpl:56` uses that account-name helper for the pod.
- `_serviceaccount.tpl:7–12` creates the requested account only when its outer entry point reaches the helper.
- The Bloom workload files are listed for modification, but these five resource entry points are not.

**Discrepancy and consequence**

The plan deliberately makes enabled zero-count roles retain declared workloads and configuration, but does not define the matching Service/ServiceAccount behavior or include the files whose current replica gates conflict with that conversion.

An enabled zero-count Bloom workload can consequently exist without its Service or requested role-specific ServiceAccount. For StatefulSets, the omitted Service also leaves the declared service identity without its corresponding resource. If an autoscaler or operator subsequently increases the count, missing ServiceAccount creation can prevent pod startup.

The builder account’s dependency on the **planner’s** count is an additional concrete obstacle to making role activation canonical; a shared-helper edit cannot fix an entry point that never invokes that helper.

**Concrete correction**

Add the five files above as **Modify** in Checkpoint B. Specify explicitly that:

- Service entry points follow their own canonical active-role predicate, retaining existing service-enabled behavior.
- ServiceAccount entry points follow their own canonical active-role predicate and `serviceAccount.create`, independently of desired replica count.
- Builder account activation uses the builder descriptor, not planner replica count.

Extend `tests/component-config/activation_test.yaml` to assert workload/config/Service/requested-account parity for enabled zero-count Bloom roles and disabled-role absence. Include a builder case with planner disabled or at zero.

**Verification limits**

Static source evidence confirms the gates and omitted inventory entries. No manifests were rendered. This finding concerns resources directly affected by the newly specified activation contract, not a general audit of existing Bloom behavior.

## Mandatory reading receipts

| Material | Receipt |
|---|---|
| Complete Codebase Details persona | Read lines **1–69**, including REVIEW instructions, test-infrastructure filtering, severity rule, and proposed-file exception. Initial large-output reads were cut; bounded reads subsequently covered the complete file. |
| Complete implementation-readiness standard | Read lines **1–37**, including zero-decision rule, stable checkpoints, exact file boundaries, actionable steps, and specific test cases. |
| Active target range | Read **every line 524–1076**, in contiguous bounded reads: 524–623, 624–723, 724–833, 834–953, 954–1076. |
| Baseline list and manifest | Read complete `baseline_reading_list.txt` **1–141** and `review_manifest.json` **1–226**. |
| Target identity | Computed SHA-256 **`eccdec6bdda685273ebec8ecffccda4a3bfc55027f33d62dd8c97a710be8672d`**, matching the manifest. |

## Source and infrastructure verification receipts

- Loaded GitButler guidance before read-only VC inspection. Resolved the target’s named starting branch to **`50bbcbec967fcb5bc47fc22f30d04860aa5288b9`**; production evidence came from that revision, not the cumulative checkout.
- Verified all **138 Modify/Delete paths** in the detailed inventory exist at that revision. Planned **Create** paths were not treated as missing-current-file defects.
- Inspected the current component emitter, configuration/name/mode helpers, pod/config mounts, workload replica handling, validation, role workload activation, runtime emitter, canary integration, memberlist Service, and relevant autoscaling/ServiceAccount helpers.
- Verified test infrastructure: `templates/extra-manifests.yaml` supports string objects evaluated with `tpl`; `.helmignore` excludes `/ci/`; the root Makefile supports the documented chart-path parameter; `charts/loki/ci/lint.sh` invokes schema generation; `.github/linters/ct.yaml` runs chart-local unit suites. The separately invoked nested-fixture test is consistent with the current discovery boundary.
- **Additional permitted repository source searches:** pinned-revision searches for retired configuration/helper consumers; replica-sensitive Bloom entry points; all workload entry-point activation; test invocation/discovery; and repository-tree existence checks. These searches identified the additional source files cited above.

## Scope and limitations

This was a **targeted static Codebase Details review**, not an exhaustive certification of every mapped implementation detail.

No network, builds, tests, installs, writes, Git mutations, commits, or public actions were performed. No shared-index searches, session/history retrieval, previous reports, old reviewed snapshots, resolution reports, `design_draft.md`, or outside scratch evidence were consulted. Simple unit-test bodies were not audited. Cached PR pages and every baseline source file were not read in full.

The scratch-test and Loki-binary claims in the document remain unverified here; no runtime or application-compatibility pass is implied.

**Next action:** add the seven omitted production entry-point files and their explicit behavior/tests to Checkpoint B’s allowlist.


## Full style report

**Consolidate three repeated contracts and correct one inventory description.** Review complete: **0 Blocker, 0 Major, 4 Nit findings**.

## Findings

All locations refer to `/Users/al03160720/oss/grafana-helm-charts/loki-component-configuration.md`.

### 1. Nit — Duplicate helper contracts create two maintenance points

**Section:** “Internal helper contracts” and “Main-chart driver cases,” lines 691–706.

**Short quotes:** “`loki.config.artifact` takes a dictionary containing ctx and roleId” and “Use this explicit internal result shape.”

**Reader effect:** Both subsections define the same emitter, artifact helper, record fields, and independent emitted-byte comparison. An implementer must compare the definitions to determine whether the driver has a distinct contract. Future edits can leave them inconsistent.

**Concrete adjustment:** Keep one authoritative helper/record definition under “Internal helper contracts.” In “Main-chart driver cases,” reference it and retain only driver-specific instructions: constructing the root, selecting caller order, decoding emitted objects, and asserting comparison fields. Preserve the exact fixture and template paths.

### 2. Nit — Replica migration guidance repeats within one subsection

**Section:** “Monolithic replica contract,” lines 627–631.

**Short quotes:** “Normalize old values against the old emitted/live desired count before upgrade” and “Before upgrade, compare the old emitted/live controller-managed count.”

**Reader effect:** The repeated migration warning and storage-validation boundary interrupt the transition from the behavior table to implementation instructions. Readers must check whether the second paragraph adds a different migration rule.

**Action: RELOCATE.**

**Concrete adjustment:** Consolidate the upgrade guidance immediately after the table into one paragraph:

> Before upgrade, compare the old emitted/live desired count with the intended new count. Old explicit zero or ignored positive values do not establish the old pod count. Without a controller, zero now means zero; use the new default or explicitly set one to retain one replica. Storage suitability requires binary/runtime validation.

Keep line 629’s implementation requirements. The table already states controller omission and mutual exclusion; repeat those only if adding a distinct implementation instruction.

### 3. Nit — Reserved-argument instructions repeat their parsing boundary

**Section:** “8. Make chart-owned arguments explicit,” lines 781–785.

**Short quotes:** “Normalize one/two leading dashes and the name before the first equals sign” and “Normalize the flag token before its first `=`.”

**Reader effect:** Repeated parsing and opaque-value instructions obscure the distinct requirement in line 785: the reserved-name list applies to the selected binary baseline, not every custom image.

**Concrete adjustment:** Keep normalization and opaque-value handling in line 781. Shorten line 785 to the baseline requirement:

> This reserved-name policy applies to the selected baseline. Supporting another binary requires auditing its aliases.

Retain the separate prohibition on treating user extras as trusted chart-generated arguments.

### 4. Nit — Copy-pasted inventory description names the wrong subject

**Section:** “9. Replace consumers and migrate tests together,” line 972.

**Short quote:** “headless service annotation overrides.”

**Affected path:** `./charts/loki/tests/service/headless_label_overrides_test.yaml`

**Reader effect:** The description duplicates the annotation-test row immediately above it and obscures the intended label-specific coverage.

**Concrete adjustment:** Replace “annotation overrides” with “label overrides.” Preserve the exact file path and existing coverage-retention requirement.

## KEEP — Decision-relevant limits

These are **not findings** and should remain substantively intact.

1. **“Test-mechanism evidence and limits,” lines 746–751:** “small probe helpers—not the future Loki renderer.” This explicitly limits the reported prototype evidence and prevents treating driver feasibility as production integration success.

2. **“Actual dependency-context fixture,” line 742:** “not automatically discovered by current main-chart CI.” This changes an implementer’s action: run and record the nested-fixture command separately unless a CI change is approved.

3. **“6. Emit objects and mount exactly the hashed file,” lines 761–765:** Offline collision-detection limits and external restart ownership identify concrete naming, migration, and rotation decisions.

4. **“7. Apply the selected port, advertisement, and protocol rules,” line 773:** “joining with mixed ports remain a required integration gate.” The required gate and stop condition appropriately distinguish source-format support from demonstrated Kubernetes behavior.

5. **“11. Verification and stop conditions,” lines 1011–1013:** Render, binary-validation, and runtime claims are separated explicitly. These limits prevent unsupported deployment-compatibility claims and identify the necessary staging decisions.

## Mandatory receipts and actual baseline

- **Persona receipt:** Read the complete `/Users/al03160720/.apm/apm_modules/google/elephant-goldfish-model/agents/style.md`, lines 1–67. Applied its REVIEW mandates; no separate standard was assigned.
- **Scope receipt:** Read every assigned target line, **524–1076 inclusive**, through bounded pages **524–713**, **714–893**, and **894–1076**. No earlier target definitions were needed.
- **Isolation receipt:** Used only direct, explicit-path reads of the persona and assigned target. No indexed search, session/history retrieval, network access, outside scratch-artifact reads, or separate previous reports were used. The assigned target itself contains reconciliation and post-review narrative; that narrative was not treated as an independent review result.
- **Baseline receipt:** This is a wording and internal-consistency review of the document as read. No independent branch/SHA baseline was established. The optional `baseline_reading_list.txt` and `review_manifest.json` were not read. Consequently, statements about existing source behavior, author approvals, scratch results, and historical workflow remain **document-reported, not independently verified**.
- **Execution receipt:** No writes, builds, tests, installs, Git operations, or public actions occurred. This is a complete assigned-range style review, **not implementation or runtime approval**.


