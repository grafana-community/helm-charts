## Structural review: adjustment needed

**Scope:** `loki-component-configuration.md`, lines 1–530.  
**Findings:** 0 Blocker, 1 Major, 1 Nit.

### 1. Major — A rejected alternative remains an open architecture choice

**Section:** `### Port, path, and protocol wiring` (lines 353–359)  
**Quote:** “require a supported set of explicit Kubernetes/gateway overrides or a clear rejection.”

**Conflicting section:** `### 11. Preserve custom listener TLS and prefixes through manual integration overrides` (lines 501–509)  
**Quote:** “rejected by author for the first release when choosing standard protocols and paths.”

**Structural problem:** The architecture section leaves the supported protocol/prefix boundary to a later implementation-plan decision, while the alternatives section records that decision as resolved. This places an authoritative requirement only in a rejected-alternative disposition and leaves competing instructions in the main requirements. An engineer reading the architecture cannot determine whether to implement override support or reject it.

**Suggested adjustment:** State the selected first-release protocol/prefix restriction in `Port, path, and protocol wiring`. Keep the rejected override design and its rationale under `Alternatives Considered`, with a cross-reference to the selected contract. Distinguish any genuinely unresolved validation details from the already resolved support boundary.

### 2. Nit — Approval and completion status differ across sections

**Sections:** Document metadata, `## Overview`, and `## Technical Plan (Architecture)`  
**Quotes:**
- Line 4: “Author-approved design — finalized; implementation not started”
- Line 22: “several existing chart integration fields must be resolved in the implementation plan”
- Line 105: “This technical plan is proposed for section approval”

**Structural problem:** The document presents three different lifecycle states without separating architecture approval from implementation-plan readiness. Readers cannot reliably tell which sections are approved and which still require decisions. This is a document-status organization issue, not a request to complete the excluded implementation inventory.

**Suggested adjustment:** Use one consistent status statement that separately identifies architecture approval, implementation-plan readiness, and implementation progress. Remove or update obsolete section-approval language.

## Checks with no findings

- Heading levels are sequential and logically nested; no skipped levels were found outside fenced examples.
- Alternatives have a dedicated section with mechanisms, benefits, costs, and dispositions. Inline comparison tables also explain the major design choices.
- Fenced examples are closed, and Markdown table rows have consistent column counts.
- Markdown links are syntactically formed; the sole local Markdown destination, `discussion_summary.md`, exists. No network validation was performed.
- The standard does not prescribe an exact heading template. No finding is raised solely because there is no standalone `Risks & Mitigations` heading; relevant boundaries and failure consequences are distributed through the architecture and alternatives.

## Read receipts and limitations

| Material | Coverage |
|---|---|
| Structural persona | Complete: `/Users/al03160720/.apm/apm_modules/google/elephant-goldfish-model/agents/structural.md`, lines 1–65 |
| Target Standard | Complete: `/Users/al03160720/.apm/apm_modules/google/elephant-goldfish-model/resources/document_standards/feature-spec-standard.md`, lines 1–39 |
| Active FeatureRange | Complete: `loki-component-configuration.md`, lines 1–530 |
| Context and provenance | Complete baseline reading list, lines 1–141; selected manifest metadata inspected. Target SHA-256 matches manifest: `637d67d7c6022609cd953d4645b6907ef5955bb3c87dce303ac5eeead68053dc` |
| Baseline used and exclusions | No baseline file contents were needed. Local predecessor-link existence was checked without reading its contents. Lines 531–874 were not inspected. No prior reports, history, memory, `design_draft.md`, network access, writes, builds, tests, or Git operations were used. |

**Parent action:** Consolidate the protocol/prefix decision into the architecture requirements and reconcile the document’s approval status.
