**Revise the configuration-object ownership and credential-handling contracts before accepting the feature specification.** Single-pass result: **3 Majors, 1 Nit; no Blocker identified.**

The root need is clear, and the document meaningfully evaluates alternatives. The source-aware port boundary, explicit runtime-validation limits, and separation of application configuration from workload controls are coherent. The findings below concern feature-level safety and consistency, not missing implementation detail.

## Major 1 — Generated and external object identities can overlap

**Target:** `/Users/al03160720/oss/grafana-helm-charts/loki-component-configuration.md`  
**Sections:** “Source selection,” lines 308–312; “Generated rendering and object emission,” line 343.  
**Quotes:** “external objects are selected only for some components”; “A role-specific object must not collide with the shared object or another role’s object.”

**Failure and impact:** The collision restriction covers generated objects but does not cover an external reference selecting an object that this same render generates.

For example, with the default base name `loki`, a generated querier can select the shared ConfigMap `loki` while a distributor selects `existingConfig: {kind: ConfigMap, name: loki, key: config.yaml}`. The supposedly external file is then chart-managed and may be overwritten by generated content. If another owner already manages that object, installation can instead fail on ownership. Either outcome contradicts the separation between complete externally managed files and generated configuration.

**Evidence checked:** Source selection and object-emission contracts in the active feature range; the naming and ownership definitions cross-referenced at lines 613–621. Starting-branch `_helpers.tpl:40–46` confirms that the default base derives from the chart name; `config.yaml` emits that generated object.  
**Unverified:** No replacement renderer exists or was executed; Kubernetes ownership behavior was not exercised.

**Actionable change:** Add a feature-level invariant: the set of generated identities and selected external identities must be disjoint by namespace, kind, and name. Reject overlaps during offline validation, regardless of selected key. Multiple external roles may still share a separately managed object.

## Major 2 — Migration lacks an explicit configuration-object ownership handoff

**Target:** `/Users/al03160720/oss/grafana-helm-charts/loki-component-configuration.md`  
**Sections:** “Source selection,” line 312; “Migration and verification requirements,” lines 389–391.  
**Quotes:** “External owners must manage the complete object they supply”; “Export every distinct old effective role file.”

**Failure and impact:** Exporting configuration does not establish how an old release-owned ConfigMap or Secret becomes externally managed. A user can preserve its name in `existingConfig`, stop generating it, and expect the existing object to remain. Helm normally removes previously managed resources omitted from an upgrade’s rendered manifest, so that transition can remove the newly referenced configuration. A subsequent pod replacement then cannot mount its file.

This is relevant to the expressly removed arrangement that generated one object while mounting an externally modified object. The feature needs an ownership transition rule, not merely a content-export procedure.

**Evidence checked:** The active migration/source contracts; starting-branch `templates/config.yaml`, which conditionally emits generated configuration without a retention annotation; `_helpers.tpl:458–468`, which independently selects the mounted reference.  
**Unverified:** No Helm upgrade, rollback, or ownership-transfer experiment was performed. The precise supported handoff procedure remains unverified.

**Actionable change:** State a safe migration policy before implementation. The simplest policy is to copy and verify the exported configuration into a distinct, separately managed object before switching the reference, retaining the old object/content for rollback as needed. If same-name adoption is intended, explicitly define and verify that ownership-transfer procedure. Include generated-to-external transitions in migration and rollback acceptance criteria.

## Major 3 — Credential exposure is absent from the feature’s security contract

**Target:** `/Users/al03160720/oss/grafana-helm-charts/loki-component-configuration.md`  
**Sections:** “Public configuration interface,” lines 268–286; “Migration and verification requirements,” line 389.  
**Quotes:** `kind: ConfigMap`; “Export every distinct old effective role file.”

**Failure and impact:** The feature introduces native-map migration and export instructions but does not warn that exported configuration may contain credentials or explain the exposure boundary of generated Secrets. Users can copy resolved credentials into default ConfigMaps, commit exported files, or treat `configStorage.kind: Secret` as protection from Helm values, rendered output, or release-state access.

The selected drafting baseline explicitly records this risk, but the feature specification does not carry it forward. This is a security requirement under the supplied standard, not a request to implement secret management.

**Evidence checked:** Complete active feature range; the selected `discussion_summary.md` security guidance; starting-branch `values.yaml:333–335`, which already documents environment-based credential injection; generated ConfigMap/Secret emission in `templates/config.yaml`.  
**Unverified:** No secret values were retrieved. Cluster RBAC, encryption settings, and operators’ export/storage practices were not assessed.

**Actionable change:** Add a short security subsection covering sensitive exports, ConfigMap visibility, and the limits of generated Secrets. Require migration instructions to preserve credential references where possible and explain that environment placeholders need matching pod injection. Warn against committing or publishing unredacted exports.

## Nit — Feature-level protocol support contradicts the recorded first-release decision

**Target:** `/Users/al03160720/oss/grafana-helm-charts/loki-component-configuration.md`  
**Section:** “Port, path, and protocol wiring,” line 359.  
**Quote:** “require a supported set of explicit Kubernetes/gateway overrides or a clear rejection.”

**Failure and impact:** The feature leaves listener TLS and HTTP-prefix support open, while “Alternatives Considered,” lines 501–509, says manual integration overrides were rejected for the first release. A reader using the feature section alone cannot tell whether this remains a design decision or only an enforcement task.

**Evidence checked:** Both passages in the active range; cross-referenced line 633 confirms the first-release standard-protocol restriction.  
**Unverified:** No implementation-level protocol enforcement was evaluated.

**Actionable change:** State the first-release rejection boundary directly in the feature architecture. Leave only the exact validation inventory and diagnostics to the implementation plan.

## Read receipts and limits

- **Mandatory reading complete:** full `agents/design_critic.md` (63 lines), full `feature-spec-standard.md`, and target **FeatureRange 1–530**.
- **Selected baseline inspected:** full `discussion_summary.md`; baseline reading list; manifest selection/cache provenance; both cached PR HTML files, with relevant discussion text extracted locally. No URLs were fetched.
- **Code evidence:** starting branch `opencode/loki-component-config` resolves to **`50bbcbec967fcb5bc47fc22f30d04860aa5288b9`**. Inspected its configuration emitters and relevant `_helpers.tpl`, `_pod.tpl`, and `values.yaml` portions. The current cumulative checkout is **`opencode/loki-kafka-examples` at `37c0c0cdb971686d1bb3035dc4a5c07625ad043b`**; it was not treated as the replacement’s starting implementation. Current workspace `Chart.yaml` identifies Loki `3.7.11`.
- **Detailed-range boundary:** inspected targeted cross-references for the starting branch, object identity/cache ownership, and protocol definitions to avoid alleging missing definitions. No implementation-readiness findings were based on DetailedRange 531–874.
- **Limits:** did not inspect every listed test or baseline file. No history, prior reports, conversations, `design_draft.md`, network requests, builds, tests, writes, or Git mutations were used. Runtime, upgrade, and security-operation outcomes remain unverified.
