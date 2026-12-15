**Reconsider the mandatory single-evaluation cache before implementation.** The replacement addresses the root configuration problem, but one architectural requirement adds substantial machinery without establishing why deterministic byte equality is insufficient.

Stage 5 Initial Zoom Out review completed: **1 Major finding, 2 Nits; no Blocker identified.** This is a design review, not implementation or runtime approval.

## Findings

### 1. Major — Single evaluation becomes an implementation objective rather than a demonstrated user requirement

**Target:** `/Users/al03160720/oss/grafana-helm-charts/loki-component-configuration.md`  
**Sections:** “One generated artifact per active role: private render cache”; “5. Build the private cache in two stages”  
**Quotes:** “one actual role evaluation”; “Cache entries have explicit building/ready state”; “use a test-only sentinel that would differ if evaluated twice.”

The user-facing correctness requirement is that the mounted file, its checksum, and wiring validation agree. The design additionally requires exactly one actual evaluation, even though it explicitly excludes nondeterministic and mutating production expressions.

That stronger requirement drives private root-context mutation, building/ready states, recursive-request detection, chart-instance isolation, request-order tests, shared-content deduplication, and test-only instrumentation. These are real costs in Helm templates, where helpers normally communicate through rendered strings. The document explains those costs but does not establish a supported use case that needs single evaluation rather than equal deterministic output. No measured rendering bottleneck is supplied either.

**Code evidence checked:** At starting revision `50bbcbec967fcb5bc47fc22f30d04860aa5288b9`:

- `charts/loki/templates/_helpers.tpl:437–452` already contains `loki.calculatedConfig` and `loki.componentConfig`.
- `charts/loki/templates/component-config.yaml` emits role content through `loki.componentConfig`.
- `charts/loki/templates/_pod.tpl:18` independently calls the same component renderer for the checksum.
- Searches of the baseline template helpers found no existing general artifact cache or role registry to reuse. Existing `mergeOverwrite` and `deepCopy` patterns can support copied merge inputs, but they do not provide the proposed lifecycle mechanism.

The current repeated rendering has genuine defects worth replacing, including its legacy evaluation sequence. That does not by itself justify a mandatory cache in the replacement.

**Simpler alternative:** Define one copied-input, deterministic, single-`tpl` rendering helper per invocation. Both object emission and checksum calculation consume its canonical final-byte output. Test decoded mounted bytes against the checksum, expression preservation, source isolation, and stable template context.

**Trade-off:** This repeats computation and does not guarantee agreement for unsupported nondeterministic expressions. It eliminates cache lifecycle and ordering machinery. If exactly one evaluation is independently required, retain that requirement but prefer explicit artifact passing through the existing workload helper boundary, or document the concrete reason that boundary cannot serve it.

The author’s approval does not resolve this simplicity objection; it records a choice whose justification remains weaker than its maintenance cost.

### 2. Nit — UI activation adds a second declaration of the same generated-role intent

**Target:** `/Users/al03160720/oss/grafana-helm-charts/loki-component-configuration.md`  
**Sections:** “UI target selection: explicit workload control”; “2. Freeze the concrete input contract”  
**Quotes:** “Add explicit root `ui.enabled`”; “native `ui.enabled` must agree with the workload control.”

Generated configurations now require users to express UI activation in both native application configuration and a chart workload boolean. The chart must maintain agreement validation instead of deriving the chart-owned target from information it has already parsed.

Gateway routing is genuinely separate and deserves its own control. Requiring two matching activation booleans before that routing decision is a smaller but avoidable reintroduction of configuration translation and coordination.

**Code evidence checked:** At the starting revision:

- `charts/loki/templates/_pod.tpl:242` appends `,ui` for eligible targets directly from `.Values.loki.ui.enabled`.
- `charts/loki/values.yaml:859–864` contains the existing UI enable flag and separate gateway routing flag.

Moving to native configuration requires reconsidering this coupling, but does not inherently require duplicating the activation input.

**Simpler alternative:** For generated eligible roles, derive UI target selection from the validated effective native `ui.enabled`. Keep an explicit workload control for external roles, whose file contents are opaque. Keep gateway routing independently controlled in either case.

**Trade-off:** Target selection becomes source-dependent. The selected design instead buys source-independent controls at the cost of duplicate generated inputs and mismatch errors. This is a bounded trade-off, not a reason to block the entire replacement.

### 3. Nit — Repeated decision history obscures the operative contract

**Target:** `/Users/al03160720/oss/grafana-helm-charts/loki-component-configuration.md`  
**Sections:** “Null behavior: experiment and author decision”; “Clarification: what the private cache does”; “Alternatives Considered”; “Reconciliation with the Approved Drafting Context”  
**Quotes:** “Author reaffirmation”; “Unresolved contradictions: none.”

Null behavior, cache selection, and rejected alternatives are explained repeatedly across the architecture, clarification subsections, alternatives, implementation steps, and reconciliation. This makes a fresh implementer repeatedly distinguish historical explanation from current requirements.

There are also stale status statements: the Overview says the “exact defaults inventory” and integration fields remain unresolved, while the later implementation plan provides concrete selections and the Finalization section says all drafting sections are approved.

**Impact:** Readers can mistake a superseded drafting status for an implementation gate, or spend effort reconciling repeated wording instead of locating the authoritative rule.

**Simpler alternative:** Keep one normative contract for each topic, one concise alternatives table, and the file inventory. Replace repeated reaffirmations with links. Update the opening status to distinguish resolved design choices from outstanding verification evidence.

**Trade-off:** Less decision history is immediately visible. Preserve only the historical rationale necessary to understand a non-obvious constraint; the full chronological explanation need not remain in the implementation document.

## What does not warrant a complexity finding

The following machinery serves concrete correctness needs rather than speculative extensibility:

- **Source-aware destination ports:** Required by the selected combination of generated custom ports and fixed external ports. Metadata-only discovery avoids a rendered-config dependency graph.
- **Canonical workload activation:** Existing activation decisions are distributed between mode helpers, workload entry points, and the component emitter. Sharing predicates prevents missing configuration for enabled, dedicated, or zero-replica workloads.
- **Copied merge inputs and explicit empty-value semantics:** Necessary to prevent cross-role mutation and preserve intentional false/zero/list replacements.
- **External references as a separate source:** Avoids hidden transformation layers and mandatory cluster access.
- **Migration and runtime gates:** Preserving storage and workload identities while changing configuration ownership legitimately requires more than a successful render.

The native-map replacement and removal of the old pipeline are well aligned with the stated maintainer concern. I found no basis to demand a compatibility switch, storage parser, template-function blacklist, or additional configuration layer.

## Baseline and revision handling

The implementation starting point is **`opencode/loki-component-config` at `50bbcbec967fcb5bc47fc22f30d04860aa5288b9`**, not the cumulative checkout.

The inspected checkout HEAD was **`37c0c0cdb971686d1bb3035dc4a5c07625ad043b`**. A read-only comparison showed downstream Kafka implementation/example changes. I excluded those changes from the starting-branch architecture assessment and inspected chart code through starting-branch blobs.

The starting branch reports chart version **22.2.0** and appVersion **3.7.11**.

## Read receipts and limitations

1. **Required review instructions — read completely**
   - `/Users/al03160720/.apm/apm_modules/google/elephant-goldfish-model/agents/zoom_out.md`, all 74 lines.
   - `/Users/al03160720/.apm/apm_modules/google/elephant-goldfish-model/resources/document_standards/zoom-out-standard.md`, all 60 lines.

2. **Target — read completely**
   - `/Users/al03160720/oss/grafana-helm-charts/loki-component-configuration.md`, lines 1–874.
   - SHA-256: `637d67d7c6022609cd953d4645b6907ef5955bb3c87dce303ac5eeead68053dc`, matching the manifest.

3. **Authorized context inspected**
   - `review_context/baseline_reading_list.txt` and manifest selection/provenance fields; no prior-review content was retrieved.
   - `discussion_summary.md`, all 192 lines.
   - Cached `review_context/pr-1105.html` and `review_context/pr-186.html`: extracted discussion/comment-body text. These support the complexity concern and breaking-replacement direction, not approval of this API.
   - GitButler guidance was loaded before read-only Git inspection.

4. **Starting-branch chart evidence inspected**
   - Full blobs: `templates/config.yaml`, `templates/component-config.yaml`, `templates/_workload.tpl`, `templates/service-memberlist.yaml`, `templates/ingester/workload.yaml`, `templates/ruler-query-frontend/workload.yaml`.
   - Relevant sections/search matches: `templates/_helpers.tpl`, `templates/_pod.tpl`, `templates/_service.tpl`, `templates/validate.yaml`, `values.yaml`, `README.md`, `Chart.yaml`, `tests/component-config/config_test.yaml`, `tests/component-config/pod_test.yaml`.
   - Code searches covered existing component/configuration helpers, mode activation, merge/copy patterns, and candidate cache/registry/artifact helpers. These paths are under `charts/loki/` at the starting revision named above.

5. **Explicitly unverified**
   - No builds, tests, installs, network requests, file writes, Git mutations, commits, or PR actions were performed.
   - I did not verify the scratch null experiment or retrieve its temporary results.
   - Helm cache feasibility, dependency-context isolation, exact replacement bytes, Loki binary compatibility, mixed-port SRV discovery, live rollout behavior, and upgrade/rollback safety remain unverified.
   - I did not inspect every listed test or certify the inventory as exhaustive. No conversation history, earlier reviews, memory, session summaries, or `design_draft.md` was read.

**Next decision:** retain or remove “exactly one evaluation” as a hard requirement before implementing the cache.
