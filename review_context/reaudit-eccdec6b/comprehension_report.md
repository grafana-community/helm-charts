## What this proposes

The document proposes a major-version replacement of the Loki chart’s existing application-configuration pipeline with a shared native `config` map and optional per-role maps. Generated configuration uses recursive map merging, list replacement, rejection of surviving nulls, and one cached rendering whose bytes also supply the pod checksum. Externally managed files are an alternative source with fixed integration requirements, not another merge layer. The replacement preserves workload and storage identities while requiring explicit migration of configuration, arguments, credentials, and external-object ownership.

## How the existing system works, per this document

The existing chart combines templated configuration, structured overrides, and convenience settings that generate native Loki configuration, while mixing some application and Kubernetes controls under `loki`. Application settings also influence workload wiring and certain activation or replica decisions, so changing configuration can affect more than the mounted file. The reviewed component-config branch already emits role-specific objects for five roles, but the proposed registry expands that support across all 27 listed roles. Existing external-file arrangements can generate one object while mounting different content, and the replacement deliberately removes that transformation chain.

## Findings

### 1. Major — The registry’s behavior-defining fields are required but not supplied

- **Active scope:** DetailedRange, lines 524–1076.
- **Exact target section:** `### 4. Register roles once and preserve workload identity`
- **Locations:** Lines 606–608 and 639–667; related UI requirement at line 555.
- **Short quotes:** “supported mode predicate, enabled-value rule, dedicated-path condition if any, memberlist membership, and UI eligibility”; “Keep current deployment-mode names and transition aliases.”

The role table supplies values keys, configuration-role IDs, executable targets, and existing-object status, but not the other fields that determine the proposed registry’s behavior. Elsewhere in the target, the document repeatedly requires preserving existing predicates and selecting “eligible” UI workloads, without listing the deployment-mode/transition mappings, per-role enablement defaults, dedicated-path gates, memberlist participants, or UI-eligible roles.

A reader can understand why a canonical registry is needed but cannot determine its required entries from this document. In particular, the reader cannot decide which roles should exist for a given topology or receive UI targets, and therefore cannot independently judge the required activation-parity and UI-agreement tests. Supply a compact behavior table or equivalent explicit rules; the existing identifier table can remain separate.

### 2. Nit — The expression-escaping migration warning lacks a usable example

- **Active scope:** DetailedRange, lines 524–1076.
- **Exact target section:** `### 12. Publication and downstream handoff`
- **Location:** Line 1021.
- **Short quote:** “Literal expressions intended for Loki, such as ruler-template braces, must be escaped once for the new Helm map”.

The warning identifies an important migration hazard but does not show the original value, its escaped native-map form, or the expected final file content. The earlier template-context section explains the single evaluation pass, but it does not supply the missing escaping example.

A reader migrating a Loki expression cannot decide exactly what “escaped once” should look like or verify that the resulting braces survive unchanged. Add one before/input/output example to distinguish Helm evaluation from the literal expression that Loki must receive.

## Distinct scope assessments

- **FeatureRange, lines 1–523:** No additional comprehension findings. The feature-level account connects the motivation, source selection, merge behavior, ports, external ownership, and migration trade-offs well enough to paraphrase. Definitions and concrete details supplied later in the same target were accepted as resolving feature-level omissions.
- **DetailedRange, lines 524–1076:** One Major and one Nit, above. The principal remaining comprehension gap is the missing concrete topology/eligibility contract, not undefined general engineering vocabulary.
- **Blockers:** None. Both the proposal and the document’s account of the existing system could be paraphrased.

## Reading receipts and limitations

- **Complete persona read:** `/Users/al03160720/.apm/apm_modules/google/elephant-goldfish-model/agents/comprehension.md`, lines 1–69.
- **Complete target read:** `/Users/al03160720/oss/grafana-helm-charts/loki-component-configuration.md`, lines 1–1076, in contiguous reads covering 1–360, 361–720, 721–974, and 975–1076.
- **Range receipt:** FeatureRange **1–523** and DetailedRange **524–1076** were evaluated distinctly; explanations elsewhere in this same target were considered before reporting gaps.
- **Source isolation:** Only the assigned persona and target were read through explicit absolute paths. No linked files, code, manifests, reports, scratch evidence, history, shared indexes, or URLs were accessed; no writes, Git actions, builds, tests, installs, network, or public actions were performed.
- **Coverage limitations:** No GoldfishContext or document standard was supplied. This is a complete isolated comprehension audit, not verification of implementation accuracy, linked evidence, upstream approval, or runtime behavior.

## Finding IDs

| ID | Raw finding | Severity |
|---|---|---|
| R2-S6-01 | Registry behavior fields lack an explicit contract | Major |
| R2-S6-02 | Expression escaping lacks a before/input/output example | Nit |
