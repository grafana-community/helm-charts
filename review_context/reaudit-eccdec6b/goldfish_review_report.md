# Goldfish Annotated Review Report (Re-audit)

**Target:** [loki-component-configuration.md](../../loki-component-configuration.md) (SHA-256: `eccdec6bdda685273ebec8ecffccda4a3bfc55027f33d62dd8c97a710be8672d`)  
**Findings source:** [consolidated_review_report.md](consolidated_review_report.md), Major actions `R2-M-01` through `R2-M-08` only  
**Code baseline verified:** `opencode/loki-component-config` at `50bbcbec967fcb5bc47fc22f30d04860aa5288b9`  
**Date:** 2026-12-16  
**Status:** resolved — all 8 Major actions (`R2-M-01`–`R2-M-08`) applied to `loki-component-configuration.md` (final SHA-256: `4405850e19a0c060e2e5457c09e383a993c36e096cfa9fc77f5fc20ecbff4b39`): 7 `PROPOSE FIX` items applied via `auto accept`, and `R2-M-01` (`ESCALATE`) resolved via author choice **Option A** (canonical pure deterministic renderer `loki.config.render`; 5-file `config-cache-contexts` fixture removed, also eliminating `R2-N-01`; net inventory: 162 files). 0 contested, 0 declined. Remaining 5 Nits (`R2-N-02`–`R2-N-06`) were outside this Major-only batch. No production files, commits, or PR content changed.

Seven Major actions are classified **PROPOSE FIX**. One Major action (`R2-M-01`) is classified **ESCALATE** because it asks whether to reverse an earlier explicit author decision or keep it as an accepted deviation. The six Nits (`R2-N-01`–`R2-N-06`) are outside this Major-only pass.

---

## Prioritized Findings & AI Suggestions

### R2-M-01: Adjudicate the cache lifecycle versus a pure renderer [Initial & Intermediate Zoom Out] — Severity: Major

- **Affected Scope:** [loki-component-configuration.md](../../loki-component-configuration.md) — `One generated artifact per active role: private render cache`, `Alternative 8`, and `5. Build the private cache in two stages`.
- **Discrepancy Description:** The updated rationale acknowledges deterministic re-rendering is correct, and a pure helper can use the same `{ctx, roleId}` caller boundary. Simplicity reviewers still find no supported capability or measured cost that requires mutable cache lifecycle state and its dedicated test harness.
- **Rationale:** The author previously selected and reaffirmed the private cache during drafting. The re-audit explicitly prohibits silently reversing that author choice.
- ***AI Suggestion:*** **ESCALATE**
- ***Justification:*** This is an explicit architectural preference trade-off between two viable designs. Choose one path before applying edits:
  - **Option A — Switch to a canonical pure deterministic renderer:** Remove the private render cache, building/ready state, recursion checks, request-order tests, and the 5-file `charts/loki/ci/fixtures/config-cache-contexts/` dependency fixture (which also eliminates Nit `R2-N-01`). `config.yaml` and `_pod.tpl` both call one copied-input, single-`tpl`, normalized-context helper `loki.config.render` via `{ctx, roleId}`. Keeps exact byte/checksum agreement for supported deterministic expressions; repeats computation per caller.
  - **Option B — Retain the private render cache as an accepted deviation:** Keep the cache, its lifecycle/isolation tests, and the 5-file dependency fixture, and explicitly record in the document that the author accepts the mutable-state and test-harness overhead despite no benchmark or functional necessity over deterministic re-rendering.
- ***Proposed Edit:*** Pending author choice between Option A and Option B.

---

### R2-M-02: Supply the registry behavior table, not just identity columns [Comprehension / Intermediate Zoom Out] — Severity: Major

- **Affected Scope:** [loki-component-configuration.md](../../loki-component-configuration.md) — `4. Register roles once and preserve workload identity`.
- **Discrepancy Description:** The 27-role table supplies values keys, configuration-role IDs, executable targets, and existing-object status, but omits mode predicates, enablement defaults, dedicated-path gates, memberlist membership, and UI eligibility.
- **Rationale:** Implementers would otherwise have to reconstruct observable activation rules while simultaneously removing storage-derived mode predicates.
- ***AI Suggestion:*** **PROPOSE FIX**
- ***Justification:*** All 27 role behaviors were verified directly from `50bbcbec967fcb5bc47fc22f30d04860aa5288b9` (`templates/*/workload.yaml`, `templates/table-manager/deployment.yaml`, `templates/_helpers.tpl:92-108,406-408`, `templates/_pod.tpl:242`, and `values.yaml`). Extending the single authoritative table makes `templates/_components.tpl` the sole production authority without introducing a predicate language.
- ***Proposed Edit:***
  - Location: `### 4. Register roles once and preserve workload identity` (immediately before and inside the 27-role table).
  - Change: Define the compact category rules once, then add `Mode / Gate`, `Enablement`, `Memberlist`, and `UI eligible` columns to the 27-role table:

**Category definitions (no storage-config inference):**

- **Mode / Gate:**
  - `Monolithic`: `deploymentMode` in `SingleBinary`, `Monolithic`, `SingleBinary<->SimpleScalable`, `Monolithic<->SimpleScalable`.
  - `SimpleScalable`: `deploymentMode` in `SimpleScalable`, `SingleBinary<->SimpleScalable`, `Monolithic<->SimpleScalable`, `SimpleScalable<->Distributed`.
  - `Distributed`: `deploymentMode` in `Distributed`, `SimpleScalable<->Distributed`.
  - `DedicatedRuler`: `Distributed` AND `ruler.enabled` is true AND `ruler.remoteEvaluationDedicatedQueryPath` is true.
  - `OptInAny`: independent of `deploymentMode`; gated solely by the component's own enablement rule.
- **Enablement:**
  - `default-true`: active unless `<key>.enabled` is explicitly boolean `false` (missing or `null` evaluates to `true`, matching `_workload.tpl:24`).
  - `opt-in-false`: active only when `<key>.enabled` is explicitly boolean `true` (missing or `null` evaluates to `false`, preventing accidental activation on `enabled: null`).
- **Memberlist:** whether pods carry `app.kubernetes.io/part-of: memberlist`.
- **UI eligible:** whether `ui.enabled: true` appends `,ui` to `-target=` and requires matching generated native `ui.enabled`.

**Authoritative 27-role behavior table (verified against `50bbcbec967fcb5bc47fc22f30d04860aa5288b9`):**

| Values key | `configRoleId` | Executable target | Mode / Gate | Enablement | Memberlist | UI eligible | Existing role object? |
|---|---|---|---|---|---|---|---|
| `singleBinary` | `single-binary` | `all` | `Monolithic` | `default-true` | `true` | `yes` | No |
| `read` | `read` | `read` | `SimpleScalable` | `default-true` | `true` | `yes` | No |
| `write` | `write` | `write` | `SimpleScalable` | `default-true` | `true` | `no` | No |
| `backend` | `backend` | `backend` | `SimpleScalable` | `default-true` | `true` | `no` | No |
| `ingester` | `ingester` | `ingester` | `Distributed` | `default-true` | `true` | `no` | Yes |
| `distributor` | `distributor` | `distributor` | `Distributed` | `default-true` | `true` | `no` | Yes |
| `querier` | `querier` | `querier` | `Distributed` | `default-true` | `true` | `yes` | Yes |
| `queryFrontend` | `query-frontend` | `query-frontend` | `Distributed` | `default-true` | `false` | `yes` | No |
| `queryScheduler` | `query-scheduler` | `query-scheduler` | `Distributed` | `default-true` | `false` | `no` | No |
| `indexGateway` | `index-gateway` | `index-gateway` | `Distributed` | `default-true` | `false` | `no` | No |
| `compactor` | `compactor` | `compactor` | `Distributed` | `default-true` | `true` | `no` | No |
| `ruler` | `ruler` | `ruler` | `Distributed` | `default-true` | `true` | `no` | Yes |
| `rulerQuerier` | `ruler-querier` | `querier` | `DedicatedRuler` | `default-true` | `true` | `no` | Yes |
| `rulerQueryFrontend` | `ruler-query-frontend` | `query-frontend` | `DedicatedRuler` | `default-true` | `false` | `no` | No |
| `rulerQueryScheduler` | `ruler-query-scheduler` | `query-scheduler` | `DedicatedRuler` | `default-true` | `false` | `no` | No |
| `bloomBuilder` | `bloom-builder` | `bloom-builder` | `Distributed` | `opt-in-false` | `false` | `no` | No |
| `bloomGateway` | `bloom-gateway` | `bloom-gateway` | `Distributed` | `opt-in-false` | `false` | `no` | No |
| `bloomPlanner` | `bloom-planner` | `bloom-planner` | `Distributed` | `opt-in-false` | `false` | `no` | No |
| `patternIngester` | `pattern-ingester` | `pattern-ingester` | `Distributed` | `opt-in-false` | `true` | `no` | No |
| `dataobjBuilder` | `dataobj-builder` | `dataobj-builder` | `Distributed` | `opt-in-false` | `false` | `no` | No |
| `dataobjCompactionPlanner` | `dataobj-compaction-planner` | `dataobj-compaction-planner` | `Distributed` | `opt-in-false` | `false` | `no` | No |
| `dataobjCompactionWorker` | `dataobj-compaction-worker` | `dataobj-compaction-worker` | `Distributed` | `opt-in-false` | `false` | `no` | No |
| `loglineIndexBuilder` | `logline-index-builder` | `logline-index-builder` | `Distributed` | `opt-in-false` | `true` | `no` | No |
| `loglineScheduler` | `logline-scheduler` | `logline-scheduler` | `Distributed` | `opt-in-false` | `false` | `no` | No |
| `loglineCompactor` | `logline-compactor` | `logline-compactor` | `Distributed` | `opt-in-false` | `false` | `no` | No |
| `overridesExporter` | `overrides-exporter` | `overrides-exporter` | `Distributed` | `opt-in-false` | `false` | `no` | No |
| `tableManager` | `table-manager` | `table-manager` | `OptInAny` | `opt-in-false` | `true` | `no` | No |

---

### R2-M-03: Add monolithic autoscaler wrappers to the atomic cutover [Codebase Details] — Severity: Major

- **Affected Scope:** [loki-component-configuration.md](../../loki-component-configuration.md) — `Monolithic replica contract`, `9. Replace consumers and migrate tests together`, and `10. Verify unchanged integrations`.
- **Discrepancy Description:** `templates/monolithic/hpa.yaml` and `templates/monolithic/so.yaml` still gate on `loki.isUsingObjectStorage` and are missing from Checkpoint B's file allowlist.
- **Rationale:** Removing `loki.storage` without updating these two wrappers can break rendering or suppress an enabled controller while `_workload.tpl` omits `spec.replicas`.
- ***AI Suggestion:*** **PROPOSE FIX**
- ***Justification:*** Verified directly in `50bbcbec967fcb5bc47fc22f30d04860aa5288b9`: both files explicitly call `loki.isUsingObjectStorage`.
- ***Proposed Edit:***
  - Location: `### 9. Replace consumers and migrate tests together` (file inventory table), `#### Monolithic replica contract`, and `### 10. Verify unchanged integrations`.
  - Change: Add two `Modify` rows to Checkpoint B:
    - `./charts/loki/templates/monolithic/hpa.yaml`: Replace `loki.isUsingObjectStorage` with the canonical active `single-binary` descriptor and `singleBinary.autoscaling.enabled`; retain target name, min/max behavior, and HPA/KEDA mutual exclusion.
    - `./charts/loki/templates/monolithic/so.yaml`: Replace `loki.isUsingObjectStorage` with the canonical active `single-binary` descriptor and `singleBinary.kedaAutoscaling.enabled`; retain target name, min/max behavior, and HPA/KEDA mutual exclusion.
  - Add `./charts/loki/tests/monolithic/hpa_test.yaml` (Modify) to verify active/disabled monolithic HPA and KEDA controller emission paired with workload `spec.replicas` omission and simultaneous-controller rejection under native fixtures.

---

### R2-M-04: Add zero-count Bloom Service/ServiceAccount conversion paths [Codebase Details] — Severity: Major

- **Affected Scope:** [loki-component-configuration.md](../../loki-component-configuration.md) — `4. Register roles once and preserve workload identity`, `9. Replace consumers and migrate tests together`, and `10. Verify unchanged integrations`.
- **Discrepancy Description:** Existing Bloom Service and ServiceAccount entry points gate on `replicas > 0` (and `bloom-builder/serviceaccount.yaml` mistakenly checks `bloomPlanner.replicas > 0`), conflicting with the zero-replica activation contract.
- **Rationale:** Enabled zero-count Bloom workloads would render without their Service or requested ServiceAccount.
- ***AI Suggestion:*** **PROPOSE FIX**
- ***Justification:*** Exhaustive scan of all templates at `50bbcbec967fcb5bc47fc22f30d04860aa5288b9` confirmed **six** Bloom Service/ServiceAccount files with `replicas > 0` outer gates (the five cited by the reviewer plus `bloom-builder/service.yaml`), and no other Service/ServiceAccount/HPA/SO files with `replicas > 0` or `isUsingObjectStorage` gates. `bloom-gateway/workload.yaml` and `bloom-planner/workload.yaml` are already in the Modify table and will drop their `replicas > 0` gates when switched to the canonical active-role predicate.
- ***Proposed Edit:***
  - Location: `### 9. Replace consumers and migrate tests together` (file inventory table) and `### 4. Register roles once and preserve workload identity`.
  - Change: Add six `Modify` rows to Checkpoint B:
    - `./charts/loki/templates/bloom-builder/service.yaml`: Gate on canonical active `bloom-builder` descriptor (remove `bloomBuilder.replicas > 0`).
    - `./charts/loki/templates/bloom-builder/serviceaccount.yaml`: Gate on canonical active `bloom-builder` descriptor and `serviceAccount.create` (fix existing `bloomPlanner.replicas > 0` dependency).
    - `./charts/loki/templates/bloom-gateway/service.yaml`: Gate on canonical active `bloom-gateway` descriptor (remove `bloomGateway.replicas > 0`).
    - `./charts/loki/templates/bloom-gateway/serviceaccount.yaml`: Gate on canonical active `bloom-gateway` descriptor and `serviceAccount.create` (remove `bloomGateway.replicas > 0`).
    - `./charts/loki/templates/bloom-planner/service.yaml`: Gate on canonical active `bloom-planner` descriptor (remove `bloomPlanner.replicas > 0`).
    - `./charts/loki/templates/bloom-planner/serviceaccount.yaml`: Gate on canonical active `bloom-planner` descriptor and `serviceAccount.create` (remove `bloomPlanner.replicas > 0`).
  - Extend `charts/loki/tests/component-config/activation_test.yaml` to assert workload, config, Service, and requested ServiceAccount parity for enabled zero-replica Bloom roles, disabled-role absence, and `bloom-builder` active while `bloom-planner` is disabled or at zero.

*(Inventory count note: adding the 2 monolithic autoscaler files + `tests/monolithic/hpa_test.yaml` + 6 Bloom files adds 9 rows, bringing the inventory from 158 to 167 if the cache is retained, or 162 if `R2-M-01` switches to a pure renderer and removes the 5 dependency-context fixture files.)*

---

### R2-M-05: Define the canary tenant default and post-coalescing behavior [Implementation Readiness] — Severity: Major

- **Affected Scope:** [loki-component-configuration.md](../../loki-component-configuration.md) — `2. Freeze the concrete input contract` (line 557).
- **Discrepancy Description:** Baseline `values.yaml:1133` defaults `lokiCanary.tenant.name` to `"self-monitoring"`, while the plan says to emit tenant identity "when explicitly configured." Coalesced `.Values` cannot distinguish a user-supplied `"self-monitoring"` from the chart default.
- **Rationale:** Implementers must otherwise guess whether to keep the default or change it to empty.
- ***AI Suggestion:*** **PROPOSE FIX**
- ***Justification:*** Setting the literal default to `""` (empty string) makes the post-coalescing rule unambiguous, matches the empty defaults of `lokiCanary.basicAuth.username` and `password`, and avoids sending `-tenant-id=self-monitoring` to single-tenant (`auth_enabled: false`) deployments by default.
- ***Proposed Edit:***
  - Location: `### 2. Freeze the concrete input contract` (line 557) and migration inventory.
  - Change: Replace the canary tenant sentence with:
    > Change the literal default of `lokiCanary.tenant.name` to `""` (empty string), matching `lokiCanary.basicAuth.username` and `lokiCanary.basicAuth.password`. Emit `-tenant-id=<value>` if and only if `lokiCanary.tenant.name` is a nonempty string after Helm coalescing, independently of native Loki `auth_enabled` and independently of bearer-token authentication.
    >
    > | Post-coalescing `lokiCanary.tenant.name` | Bearer token enabled? | Emitted canary args |
    > |---|---|---|
    > | Omitted (chart default `""`) | No / Yes | Omit `-tenant-id` (emit `-bearer-token-file=...` if bearer enabled) |
    > | Empty string `""` or `null` | No / Yes | Omit `-tenant-id` (emit `-bearer-token-file=...` if bearer enabled) |
    > | Nonempty string (e.g. `"self-monitoring"`) | No | Emit `-tenant-id=<value>` (plus `-user`/`-pass` only if both basicAuth fields are nonempty) |
    > | Nonempty string (e.g. `"self-monitoring"`) | Yes | Emit `-tenant-id=<value>` and `-bearer-token-file=...` (reject nonempty basicAuth) |
    >
    > Update `charts/loki/tests/canary/bearer_token_test.yaml` to set `lokiCanary.tenant.name` explicitly where `-tenant-id=self-monitoring` is asserted, add omitted/empty/null tenant cases, and document the default change from `"self-monitoring"` to `""` in the 23.0.0 migration guide.

---

### R2-M-06: Define the dedicated-ruler agreement boundary [Implementation Readiness] — Severity: Major

- **Affected Scope:** [loki-component-configuration.md](../../loki-component-configuration.md) — `3. Supply only the selected visible wiring defaults` (line 600).
- **Discrepancy Description:** The plan says "generated native evaluation settings must explicitly match the selected topology" without deciding whether Helm enforces `ruler.evaluation` fields at render time or treats them as an operator/binary/runtime obligation.
- **Rationale:** Implementers cannot tell whether to reject omitted `ruler.evaluation`, local mode, or differently spelled frontend DNS addresses.
- ***AI Suggestion:*** **PROPOSE FIX**
- ***Justification:*** Making dedicated-ruler `ruler.evaluation` an **operator-owned application contract** is consistent with the design's core rule not to duplicate Loki application semantics or DNS-equivalence parsing in Helm. The existing pure address helper `loki.rulerQueryFrontendAddress` stays available for visible native expressions.
- ***Proposed Edit:***
  - Location: `### 3. Supply only the selected visible wiring defaults` (line 600) and `charts/loki/tests/ruler/dedicated_query_path_test.yaml` inventory row.
  - Change: Replace `"Enabling dedicated ruler workloads does not justify a second hidden YAML merger: generated native evaluation settings must explicitly match the selected topology, and external owners must supply their equivalent."` with:
    > Enabling `ruler.remoteEvaluationDedicatedQueryPath` activates the dedicated ruler query-path workloads (`rulerQuerier`, `rulerQueryFrontend`, `rulerQueryScheduler`) and their topology arguments, but Helm does **not** inject or validate native `ruler.evaluation` settings during rendering. Configuring `ruler.evaluation.mode: remote` and `ruler.evaluation.query_frontend.address` (for example using the pure `loki.rulerQueryFrontendAddress` helper) is an operator-owned application contract verified with the intended Loki binary and runtime checks.
  - Update the `charts/loki/tests/ruler/dedicated_query_path_test.yaml` row to assert that dedicated workloads and config objects render from the topology flag without Helm rejecting omitted `ruler.evaluation`, local evaluation mode, or custom remote addresses, while dedicated-ruler fixtures demonstrate the explicit native `ruler.evaluation` block.

---

### R2-M-07: Calibrate the ownership-transition support claim [Style] — Severity: Major

- **Affected Scope:** [loki-component-configuration.md](../../loki-component-configuration.md) — `Generated-to-external ownership transition` (lines 380 and 388).
- **Discrepancy Description:** Line 380 introduces the procedure as `"use this supported transition:"`, contradicting line 388's `"Verify this transition and rollback operationally before claiming them supported."`
- **Rationale:** Operators could read an unverified procedure as already verified and supported.
- ***AI Suggestion:*** **PROPOSE FIX**
- ***Justification:*** Straightforward text calibration that preserves the verification gate.
- ***Proposed Edit:***
  - Location: `#### Generated-to-external ownership transition` (line 380).
  - Change: Replace `"For a configuration object owned by the old release, use this supported transition:"` with `"For a configuration object owned by the old release, the proposed transition is:"`. Keep line 388's operational verification gate unchanged.

---

### R2-M-08: Distinguish specified contracts from outstanding evidence in Overview [Zoom Out / Style] — Severity: Major

- **Affected Scope:** [loki-component-configuration.md](../../loki-component-configuration.md) — `Overview` (line 22).
- **Discrepancy Description:** Line 22 says `"The exact defaults inventory, supported-Helm evidence, cache lifecycle details, and several existing chart integration fields must be resolved in the implementation plan"`, contradicting later sections that already specify those contracts.
- **Rationale:** Readers cannot separate completed design contracts from unperformed implementation and verification evidence.
- ***AI Suggestion:*** **PROPOSE FIX**
- ***Justification:*** Straightforward status calibration separating design specification from execution evidence.
- ***Proposed Edit:***
  - Location: `## Overview` (line 22).
  - Change: Replace `"This document is not yet a complete implementation specification. The exact defaults inventory, supported-Helm evidence, cache lifecycle details, and several existing chart integration fields must be resolved in the implementation plan."` with `"The Technical Plan and Detailed Implementation Plan specify the intended contracts, file inventory, and checkpoints. Implementation, supported-toolchain checks, binary validation, and runtime gates remain outstanding; see Verification and stop conditions."`

---

## Approval Boundary

No edits have been applied to `loki-component-configuration.md`, production files, commits, branches, or PR #1105. All artifacts remain local and uncommitted.
