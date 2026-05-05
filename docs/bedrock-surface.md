# Bedrock surface

The v1 release ships a minimum Bedrock surface: model invocation IaC plus at least one Bedrock managed feature beyond bare invocation.

## Required at v1

| # | Bedrock element | Minimum v1 shape |
|---|---|---|
| 1 | **Model invocation** | IAM role scoped for `bedrock:InvokeModel` (and/or the Converse API) over a stated model family. Region pinned (`us-east-1` recommended default with model-availability caveat for other regions). |
| 2 | **At least one managed feature** | One of {Bedrock Guardrails, Bedrock Knowledge Bases, Bedrock Agents/action groups}, configured via IaC. |

## Recommended default for the "one of" choice

**Bedrock Guardrails.** Lowest IaC surface, highest governance signal, no corpus dependency. Demonstrates content-filtering policy, denied-topics list, and PII redaction patterns — all clean public-safe surfaces.

Alternatives:

- **Knowledge Bases** — strongest cross-portfolio tie-in (vector retrieval), but adds corpus dependency. Acceptable; the corpus reference (path / URL) lives in `data/DATA-SOURCE.md` at v1, not in this repo's tree.
- **Agents / action groups** — most "agentic," but overlaps semantically with the sibling `agent-runtime-observability` repo's lane. Not recommended at v1 to avoid sister-repo drift.

## Optional v1 add (recommended but not required)

- **Bedrock prompt caching** stanza where the chosen model supports it. Demonstrates cost-judgment beyond the budget alert.
- **Lambda invocation harness** — small (one Lambda function), documented as the entry point for the canonical `terraform plan` demo.

## v0 status

`terraform/bedrock/invocation.tf` and `terraform/bedrock/guardrails.tf` are stub files at v0 (each contains only a `# v0 PLACEHOLDER` HCL comment). No Bedrock resource declarations at v0. The choice between Guardrails / Knowledge Bases / Agents is a v1 implementation-packet decision — only the recommended-default Guardrails is stubbed at v0; Knowledge Bases and Agents stubs are added by the implementation packet if chosen.
