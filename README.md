# aws-bedrock-iac-reference

A Bedrock-anchored AWS reference architecture, expressed as Terraform IaC, with cost, security, and cloud-hygiene posture readable in the code — not a generic Terraform tutorial, not a static architecture diagram, and not a tool comparison.

## Status

This repository is currently a scaffold. The Bedrock IaC, dry-run output, and cost / security artifacts land in a subsequent release; see [`ROADMAP.md`](./ROADMAP.md).

## What the next release will demonstrate

A Bedrock-anchored AWS reference, expressed as Terraform IaC, that:

- runs `terraform validate` end-to-end and ideally `terraform plan` + `tfsec` + `checkov` on a 16 GB laptop with no AWS credentials configured;
- ships Bedrock-specific managed-service judgment: model-invocation IAM plus at least one of {Bedrock Guardrails, Bedrock Knowledge Bases, Bedrock Agents / action groups};
- ships explicit security artifacts (IAM least-privilege roles, KMS customer-managed keys, VPC + endpoints, TLS-only S3 bucket policy, Bedrock Guardrails configuration where chosen);
- ships explicit cost artifacts (budget alert IaC, cost-allocation tags, per-resource cost estimate with Pricing Calculator URL and capture date, Lambda concurrency cap);
- ships explicit operations artifacts (CloudWatch log groups with retention, X-Ray tracing, structured logging schema, backup and recovery posture);
- carries graph-aware retrieval *context* via one optional graph-backend module — Pattern A: Neptune Serverless + S3 + RDS PostgreSQL relational; or Pattern B: Apache AGE on RDS PostgreSQL + S3 — with the composition deviation rule documented;
- commits dry-run output (`terraform plan`, `tfsec`, `checkov`) under `plans/canonical/` so a reviewer can rerun the gate locally.

## Repository shape

| Path | Purpose today |
|---|---|
| `terraform/bedrock/` | Stub `.tf` files for model-invocation IAM and the chosen managed feature (Guardrails recommended default). |
| `terraform/network/` | Stub `.tf` files for VPC, endpoints, security groups. |
| `terraform/storage/` | Stub `.tf` files for S3 (versioned, TLS-only) and KMS CMKs. |
| `terraform/observability/` | Stub `.tf` files for CloudWatch and X-Ray. |
| `terraform/cost/` | Stub `.tf` files for budgets and tags. |
| `terraform/graph/` | Placeholder. The next release picks Pattern A (Neptune Serverless) or Pattern B (Apache AGE on RDS) per the graph-context doc. |
| `policies/` | Placeholder. The next release ships JSON policy snippets with attribution. |
| `examples/` | Placeholder. The next release ships composed example modules. |
| `scripts/` | `plan.sh`, `tfsec.sh`, `checkov.sh` stubs that print status and exit non-zero today. |
| `plans/` | Placeholder. The next release ships dry-run output here. |
| `tests/` | Smoke test that verifies the file structure. |
| `docs/` | Documentation describing architecture, Bedrock surface, graph context, cost estimate (structural placeholder), security posture, operations. |
| `Makefile` | `make smoke` runs the smoke test. Other targets print status and exit non-zero. |

## Reproduce

```bash
git clone https://github.com/Ariel-J-Lee/aws-bedrock-iac-reference.git
cd aws-bedrock-iac-reference
make smoke   # verifies the file structure is intact
```

The canonical dry-run (`terraform validate`, `terraform plan`, `tfsec`, `checkov`) arrives in a subsequent release.

## License

[Apache-2.0](./LICENSE).

## Adjacent repositories

- [`production-rag-eval-harness`](https://github.com/Ariel-J-Lee/production-rag-eval-harness) — retrieval-quality evaluation harness.
- [`agent-runtime-observability`](https://github.com/Ariel-J-Lee/agent-runtime-observability) — governed agent runtime with traces, retries, policy gates, and failure-mode analysis.

Cross-references are descriptive only; this repository does not deploy them or evaluate them, and is not the deployment home for any of them.
