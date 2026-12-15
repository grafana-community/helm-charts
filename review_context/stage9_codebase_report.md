## Stage 9 — Codebase Details: changes required

**Result: 3 Major findings. No confirmed Blocker-level current-state contradiction.** The detailed plan is not yet implementation-ready under the Zero-Decision Rule.

Reviewed against **`opencode/loki-component-config` at `50bbcbec967fcb5bc47fc22f30d04860aa5288b9`**, not the cumulative checkout.

### 1. Major — Removed builder inputs outside `loki.*` lack a migration decision

**Target:** `### 2. Freeze the concrete input contract`, lines 554–575  
**Quote:** “The removed-input inventory for this branch is:”

Related target: `### 3. Supply only the selected visible wiring defaults`, lines 579–581.

**Source evidence at `50bbcbec967fcb5bc47fc22f30d04860aa5288b9`:**

- `charts/loki/values.yaml:369–372` adds `.Values.migrate.fromDistributed.memberlistService` to native `memberlist.join_members` when `.enabled` is true.
- `charts/loki/values.yaml:2104–2112` exposes that migration interface and describes its purpose: joining the old deployment’s ring.
- `charts/loki/values.yaml:464–467` translates root `tableManager.retention_deletes_enabled` and `tableManager.retention_period` into native `table_manager` settings.
- `charts/loki/values.yaml:9801–9804` supplies those retention inputs’ defaults.
- Repository searches found these application transformations only inside the old `loki.config` template; the corresponding schema entries also exist in `charts/loki/values.schema.json`.

**Mismatch/omission:** The plan removes that builder but does not classify these existing root-level application-convenience inputs. They are absent from the migration inventory and from the explicit field moves. They are not merely Kubernetes-facing settings.

Following the plan literally can leave accepted controls that no longer affect the generated application file. For `migrate.fromDistributed`, this can remove the old-ring join member. For table-manager, it can drop explicitly configured retention behavior despite the stated boundary against changing retention.

This is an **omitted proposed migration contract**, not a claim that the replacement has already introduced a regression.

**Required correction:** Explicitly decide the disposition of:

- `migrate.fromDistributed.enabled` / `.memberlistService`
- `tableManager.retention_deletes_enabled`
- `tableManager.retention_period`

Consistent with the selected native-map design, document their native replacements, remove obsolete defaults, reject observable retained legacy inputs, and add focused migration cases. If any are intentionally retained, specify their exact behavior without restoring a hidden application builder.

### 2. Major — Wiring-sensitive validation still lacks the promised exact inventory

**Target:** `### 8. Make chart-owned arguments explicit`, line 637  
**Quote:** “and known wiring-sensitive server/memberlist listener/protocol/prefix arguments.”

Related target: `### 7. Apply the selected port, advertisement, and protocol rules`, line 633.

**Source evidence at `50bbcbec967fcb5bc47fc22f30d04860aa5288b9`:**

- `charts/loki/templates/_pod.tpl:239–242` emits chart-managed configuration, advertisement, and target arguments.
- `charts/loki/templates/_pod.tpl:247–249` concatenates global/default/component extra arguments into the same container argument list.
- `charts/loki/templates/_pod.tpl:255–264` supplies the Kubernetes listener ports independently.
- `charts/loki/templates/_service.tpl:46–50,115–119` supplies Service ports independently.
- `charts/loki/templates/service-memberlist.yaml:19–23` defines the memberlist Service’s named port and target.
- Earlier target cross-reference, `loki-component-configuration.md:365`, explicitly says to “Record the exact reserved-flag list … before implementation.”
- Approved context, `discussion_summary.md:98`, likewise leaves the exact set of other wiring-sensitive listener fields to an inventory.

**Mismatch/omission:** The detailed plan names six reserved controls, but delegates the remaining listener/protocol/prefix boundary to the implementer through “known” arguments and “incompatible” blocks. It does not provide the complete native-field and CLI-flag matrix or precise acceptance rules.

That leaves substantive choices about which overrides can invalidate the independent Kubernetes wiring, which explicit values are compatible, and which spellings must be rejected. The earlier requirement to establish this inventory has not been fulfilled by the active implementation range.

This is an **unresolved proposed validation mechanism**. I did not verify the complete Loki flag surface from local Loki source and do not claim a specific unlisted flag is confirmed to bypass the future validator.

**Required correction:** Supply the exact reserved flag names and native field paths for the selected binary contract, including acceptance/rejection rules for explicitly supplied values. Specify corresponding test cases for the supported dash/value encodings and distinguish listener TLS restrictions from allowed client/storage TLS.

### 3. Major — Cache test infrastructure is required but not designed within the closed file boundary

**Target:** `### 5. Build the private cache in two stages`, line 609  
**Quote:** “use a test-only sentinel that would differ if evaluated twice and assert reuse across object and pod callers in either order.”

Related target: `### 9. Replace consumers and migrate tests together`, lines 645 and 798  
**Quote:** “the complete intended file-change list”; “object/pod reuse in either request order … and chart-instance isolation.”

**Source evidence at `50bbcbec967fcb5bc47fc22f30d04860aa5288b9`:**

- Root `Makefile:3–14` runs the normal `helmunittest/helm-unittest:4.2.0-1.1.0` container with strict YAML suites selected by `tests/**/*.yaml`.
- `.github/linters/ct.yaml` invokes the same YAML-suite mechanism through `helm unittest --strict --file 'tests/**/*.yaml'`.
- `.github/workflows/ci.yaml:60–65` installs helm-unittest `1.3.0` for CI.
- `charts/loki/tests/component-config/config_test.yaml:3–5` selects production `component-config.yaml` and `config.yaml`.
- `charts/loki/tests/component-config/pod_test.yaml:3–7` selects production workload templates and `config.yaml`.
- The baseline `charts/loki/tests/` tree contains YAML suite files; no existing dedicated cache-driver chart/template or dependency-isolation fixture was identified.

**Mismatch/omission:** The plan specifies important outcomes but not the test machinery that produces and observes them:

- Where the sentinel is evaluated and how its reuse is asserted.
- How both first-caller orders are forced.
- How separate sibling/dependency chart instances are constructed.
- How recursive cache requests are induced without introducing supported production debug inputs.

Adding a YAML suite does not itself define those drivers. The inventory is explicitly closed, yet it contains no identified support fixture for these scenarios and no concrete recipe using existing infrastructure. A fresh implementer must design the harness and potentially expand the write allowlist.

This is **not a claim that helm-unittest cannot implement these tests**. It is a missing infrastructure design under the implementation-readiness standard.

**Required correction:** Describe the exact supported test mechanism, driver inputs, assertions, and invocation. Add any required test-only chart/template/fixture paths to the action inventory, or explain precisely how the existing allowed paths cover these cases without production debug controls.

## Read receipts and provenance

1. **Complete required persona:**  
   `/Users/al03160720/.apm/apm_modules/google/elephant-goldfish-model/agents/codebase_details.md`, lines **1–69**. The initially shortened result was retrieved completely.

2. **Complete required standard:**  
   `/Users/al03160720/.apm/apm_modules/google/elephant-goldfish-model/resources/document_standards/implementation-readiness-standard.md`, lines **1–37**.

3. **Complete active target:**  
   `loki-component-configuration.md`, lines **531–874**, including reconciliation and finalization.  
   SHA-256: `637d67d7c6022609cd953d4645b6907ef5955bb3c87dce303ac5eeead68053dc`, matching `review_context/review_manifest.json`.

4. **Baseline selection:**  
   Read the complete `review_context/baseline_reading_list.txt` (141 lines) and relevant manifest provenance, including its target hash, active ranges, permitted context, and proposed-file list. Loaded GitButler guidance before revision inspection. Resolved the named starting branch to the SHA reported above.

## Actual baseline inspected and coverage limits

- **Production contracts inspected:** configuration emitters; `_helpers.tpl` configuration/name/mode/discovery helpers; pod/workload configuration, arguments, mounts, and activation; memberlist and runtime objects; table-manager activation; canary credentials; gateway helper excerpts; legacy-port consumers; and activation/target/memberlist mappings across all 26 `workload.yaml` entry points plus table-manager. Inspected the old application builder and relevant root input declarations in `values.yaml`, along with `Chart.yaml`.
- **Infrastructure inspected:** root `Makefile`, `charts/loki/ci/lint.sh`, `.github/linters/ct.yaml`, `.github/linters/.schema.yaml`, relevant CI workflow sections, configuration suite template selection, CI storage fixture loading, and schema-validation assertions. Simple unit-test bodies were not generally audited; selected bodies were consulted only for infrastructure contracts.
- **Additional bounded checks:** checked every `Modify`/`Delete` inventory path for existence at the selected revision; none was missing. Searched baseline templates for legacy application consumers outside the inventory. Inspected named-port integration excerpts from network policy and ServiceMonitor templates. Consulted `discussion_summary.md:1–150` and earlier target definitions only for contract cross-references.
- **Not exhaustively inspected:** every baseline file, every CI values scenario, the complete README/schema, all gateway paths, and cached PR pages. No claim of full-file audit coverage is made for those areas. The Loki v3.7.11 DNS-SRV implementation claim and runtime behavior remain unverified here.
- **Execution restrictions honored:** no network, builds, tests, installs, workspace writes, Git mutations, commits, public messages, prior reports, reviewer outputs, `design_draft.md`, or conversation/session history were used. Explicit `Create` paths were not treated as missing-file findings.
