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
