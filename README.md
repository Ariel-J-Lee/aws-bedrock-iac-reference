# aws-bedrock-iac-reference

A Bedrock-anchored AWS reference architecture, expressed as Terraform IaC, with cost, security, and cloud-hygiene posture readable in the code — not a generic Terraform tutorial, not a static architecture diagram, and not a tool comparison.

## Status

**v1 — Tier 4 dry-run.** This release ships real Terraform IaC, runs `terraform validate` + `terraform plan` + `tfsec` + `checkov` end-to-end, and commits the captured outputs under [`plans/canonical/`](./plans/canonical/). No live AWS deployment at any version of this repo; see [`docs/evidence-tier.md`](./docs/evidence-tier.md) for the tier discipline.

## What this release demonstrates

A Bedrock-anchored AWS reference, expressed as Terraform IaC, that:

- runs `terraform validate` end-to-end across six modules (50 declared resources) with zero validation errors;
- runs `terraform plan` against a placeholder profile on a 16 GB laptop with no AWS credentials configured;
- ships **Bedrock-specific managed-service judgment**: `bedrock:InvokeModel` IAM scoped to a stated model family + a real Bedrock Guardrails configuration with content filters, denied topics, and PII redaction;
- ships **explicit security artifacts**: least-privilege IAM with permission boundary, customer-managed KMS keys, private VPC + 4 VPC endpoints (Bedrock runtime, KMS, CloudWatch Logs, S3), TLS-only S3 bucket policy, VPC flow logs, and the default VPC security group locked closed;
- ships **explicit cost artifacts**: AWS Budgets monthly threshold with both ACTUAL and FORECASTED notifications, cost-allocation tag set applied across all taggable resources, and a per-resource cost estimate with public-pricing capture date in [`docs/cost-estimate.md`](./docs/cost-estimate.md);
- ships **explicit operations artifacts**: CloudWatch log groups with 365-day retention encrypted by the CMK, X-Ray sampling rule, structured-logging schema documented in [`docs/operations.md`](./docs/operations.md);
- carries **graph-aware retrieval context** via Pattern A — Neptune Serverless attached to the same VPC, encrypted by the CMK, with audit logging enabled;
- commits **dry-run evidence**: `plans/canonical/{validate,plan,tfsec,checkov}.txt` plus a `manifest.json` carrying captured-at date, Terraform + provider versions, scanner versions, plan hash, placeholder profile, backend, composition deviation block, and cost-table public-safety attestation.

## Repository shape

| Path | Purpose |
|---|---|
| `terraform/` | Six composed modules: `network`, `storage`, `observability`, `cost`, `bedrock`, `graph`. Top-level `main.tf` orchestrates them. |
| `terraform/bedrock/lambda_src/` | Minimal Lambda handler — the canonical Bedrock-invocation entry point. Public reference, not a deployable application. |
| `plans/canonical/` | Tier-4 dry-run artifacts: `validate.txt`, `plan.txt`, `tfsec.txt`, `checkov.txt`, `manifest.json`. |
| `docs/` | Architecture, Bedrock surface, security posture, cost estimate, operations, evidence tier, graph context. |
| `policies/` | Placeholder; future packets ship JSON policy snippets with attribution. |
| `examples/` | Placeholder; future packets ship composed example modules. |
| `scripts/` | `run_canonical.sh` refreshes every artifact under `plans/canonical/`; `plan.sh` / `tfsec.sh` / `checkov.sh` are convenience wrappers. |
| `tests/smoke.sh` | File-structure + dry-run-artifact check. |
| `Makefile` | `smoke`, `validate`, `plan`, `tfsec`, `checkov`, `canonical` — every target does real work. |

## Reproduce

```bash
git clone https://github.com/Ariel-J-Lee/aws-bedrock-iac-reference.git
cd aws-bedrock-iac-reference

# Toolchain — install the EXACT versions pinned in plans/canonical/manifest.json
# so the captured artifacts reproduce byte-for-byte (Linux x86_64 paths shown):
# - Terraform 1.9.8     https://releases.hashicorp.com/terraform/1.9.8/
# - tfsec 1.28.13       https://github.com/aquasecurity/tfsec/releases/tag/v1.28.13
# - checkov 3.2.527     pip install checkov==3.2.527
# Provider versions (AWS 5.100.0, random 3.8.1, archive 2.7.1) are pinned in
# the committed terraform/.terraform.lock.hcl.

make smoke         # file-structure + dry-run-artifact contract
make validate      # terraform validate (Tier 3 floor)
make canonical     # validate + plan + tfsec + checkov; refreshes plans/canonical/
```

`make canonical` runs against a placeholder AWS profile (mock credentials, region pinned to `us-east-1`, EC2 IMDS disabled). No live AWS-side call occurs; the AWS provider is configured with the documented `skip_*` knobs. The captured outputs in `plans/canonical/` were produced this way.

## Limits and non-claims

- **No live AWS deployment** at any version. Tier 5 (live runtime) and Tier 6 (customer-visible proof) are anti-claims for this repo.
- **No real cost-bill data.** Cost numbers in [`docs/cost-estimate.md`](./docs/cost-estimate.md) come from the public AWS Pricing Calculator, captured `2026-05-07`. No customer-derived workload sizing.
- **Dry-run-only Lambda.** The Bedrock-invoking Lambda's handler is a public reference; it is never invoked at any version of this repo.
- **Single-region, multi-AZ, single-account.** Multi-region, multi-account, cross-region replication, and full secret-rotation IaC are deferred to v2 (see [`ROADMAP.md`](./ROADMAP.md)).
- **Terraform-only.** Pulumi and CDK are noted as alternatives; no head-to-head comparison ships here.
- **Reference, not deployment home.** This repo does not deploy `production-rag-eval-harness` or `agent-runtime-observability`.

## License

[Apache-2.0](./LICENSE). The repository ships no third-party policy text or dataset; everything in `terraform/`, `docs/`, `plans/`, and `scripts/` is original to this project.

## Adjacent repositories

- [`production-rag-eval-harness`](https://github.com/Ariel-J-Lee/production-rag-eval-harness) — retrieval-quality evaluation harness.
- [`agent-runtime-observability`](https://github.com/Ariel-J-Lee/agent-runtime-observability) — governed agent runtime with traces, retries, policy gates, and failure-mode analysis.

Cross-references are descriptive only; this repository does not deploy them or evaluate them, and is not the deployment home for any of them.
