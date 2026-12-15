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
