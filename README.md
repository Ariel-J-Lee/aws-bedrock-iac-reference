# aws-bedrock-iac-reference

A Bedrock-anchored AWS reference architecture, expressed as IaC, with cost, security, and cloud-hygiene posture you can read in the code — not a generic Terraform tutorial, not a static architecture diagram, and not a tool comparison.

## v0 status

This repository is a v0 controlled scaffold. The IaC release contract lives in private planning materials; Tier-4 dry-run evidence target arrives in a future implementation packet.

There are **no real `terraform plan` outputs, no real `tfsec` results, no real `checkov` results, no real cost numbers, no real cloud-deployment evidence, no retrieval-evaluation results, and no runtime implementation proof** at v0. Empty directories and stub `.tf` files are intentional placeholders, not omitted evidence.

## What the v1 release will demonstrate

A Bedrock-anchored AWS reference, expressed as Terraform IaC, that:

- runs `terraform validate` (Tier 3 floor) and ideally `terraform plan` + `tfsec` + `checkov` (Tier 4 dry-run preferred) on a 16 GB laptop with no AWS credentials configured;
- ships Bedrock-specific managed-service judgment: model invocation IAM plus at least one of {Bedrock Guardrails, Bedrock Knowledge Bases, Bedrock Agents/action groups};
- ships explicit security artifacts (IAM least-privilege roles, KMS CMKs, VPC + endpoints, TLS-only S3 bucket policy, Bedrock Guardrails configuration where chosen);
- ships explicit cost artifacts (budget alert IaC, cost-allocation tags, per-resource cost estimate with Pricing Calculator URL and capture date, Lambda concurrency cap);
- ships explicit operations artifacts (CloudWatch log groups with retention, X-Ray tracing, structured logging schema, backup and recovery posture);
- carries graph-aware retrieval *context* via one optional graph-backend module (Pattern A: Neptune Serverless + S3 + RDS PostgreSQL relational; or Pattern B: Apache AGE on RDS PostgreSQL + S3) with the composition deviation rule documented;
- commits dry-run output (`terraform plan`, `tfsec`, `checkov`) under `plans/canonical/` so a reviewer can rerun the gate locally.

See [`ROADMAP.md`](./ROADMAP.md) for the v0 → v1 trajectory and open decisions.

## Repository shape

| Path | Purpose at v0 |
|---|---|
| `terraform/bedrock/` | Stub `.tf` files for model invocation IAM and the chosen managed feature (Guardrails recommended default). Inert at v0; each contains only a `# v0 PLACEHOLDER` HCL comment. |
| `terraform/network/` | Stub `.tf` files for VPC, endpoints, security groups. |
| `terraform/storage/` | Stub `.tf` files for S3 (versioned, TLS-only) and KMS CMKs. |
| `terraform/observability/` | Stub `.tf` files for CloudWatch and X-Ray. |
| `terraform/cost/` | Stub `.tf` files for budgets and tags. |
| `terraform/graph/` | Placeholder. v1 picks Pattern A (Neptune Serverless) or Pattern B (Apache AGE on RDS) per the graph-context doc. |
| `policies/` | Placeholder. v1 ships JSON policy snippets with attribution. |
| `examples/` | Placeholder. v1 ships composed example modules. |
| `scripts/` | `plan.sh`, `tfsec.sh`, `checkov.sh` non-tricked stubs that print v0 status and exit non-zero. |
| `plans/` | Placeholder. v1 ships real Tier-4 dry-run output here. **No fake plan output at v0.** |
| `tests/` | One real smoke test that verifies the v0 file structure. |
| `docs/` | Real documentation describing the v1 contract: architecture, Bedrock surface, graph context, cost estimate (structural placeholder), security posture, operations, evidence tier. |
| `Makefile` | `make smoke` runs the v0 smoke test. Other targets print v0 status and exit non-zero. |

## Reproduce

`v0 ships a scaffold; reproducing the canonical dry-run (`terraform validate`, `terraform plan`, `tfsec`, `checkov`) lands at v1 in a future implementation packet.`

```bash
git clone https://github.com/Ariel-J-Lee/aws-bedrock-iac-reference.git
cd aws-bedrock-iac-reference
make smoke   # verifies the v0 file structure is intact
```

## License

[Apache-2.0](./LICENSE).

## Adjacent public portfolio repositories

These are sibling public repos under the same author. Each is its own scope; this repo does not deploy them or evaluate them, and is not the deployment home for any of them.

- `production-rag-eval-harness` — retrieval-quality evaluation harness.
- `agent-runtime-observability` — governed agent runtime with traces, retries, policy gates, and failure-mode analysis.

Cross-repo deployment is not part of any version of this repo.
