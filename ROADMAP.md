# Roadmap

## Tier ladder

- **v1** (this commit): **Tier 4 — `terraform plan` + `tfsec` + `checkov` dry-run.** Real IaC, real captured outputs under [`plans/canonical/`](./plans/canonical/). No live AWS deployment.
- Tier 5 (live runtime against deployed system) and Tier 6 (customer-visible proof) are **anti-claims** for this repo at every version.

## v1 release contract — shipped

### Bedrock surface (shipped)

| # | Bedrock element | Shape in this release |
|---|---|---|
| 1 | **Model invocation** | `bedrock:InvokeModel` + `Converse` IAM role scoped to `anthropic.claude-3-5-sonnet-20241022-v2:0` (region pinned `us-east-1`). |
| 2 | **Bedrock Guardrails** | Content filters (HIGH on violence/hate/sexual/misconduct/prompt-attack; MEDIUM on insults), denied topics (PrivateCustomerData, FinancialAdvice), PII redaction (EMAIL/PHONE anonymized; SSN/credit-card blocked), profanity word list. Initial published version. |

### Supporting AWS surface (shipped)

| Surface | Shape in this release |
|---|---|
| **IAM** | Lambda execution role + permission boundary + per-action Resource ARNs; `Resource: "*"` only on the EC2 network-interface and X-Ray put-* APIs that AWS does not allow scoping (documented in `plans/canonical/manifest.json#scanner_status.checkov.suppressions`). |
| **KMS** | Customer-managed CMK with explicit key policy (root + CloudWatch Logs service grant); rotation enabled; 30-day deletion window. |
| **VPC** | Private subnets only; default SG locked closed; 4 VPC endpoints (Bedrock runtime, KMS, CloudWatch Logs, S3); flow logs to CloudWatch with 365-day retention. |
| **S3** | Versioned data bucket + access-logs bucket. Both: SSE-KMS, public-access-block enabled, TLS-only bucket policy, lifecycle rules (90-day non-current-version expiration on data; 365-day expiration on logs). |
| **CloudWatch** | Log groups for Lambda + Bedrock + VPC flow, all with 365-day retention encrypted by the CMK. |
| **X-Ray** | Sampling rule scoped to the v1 service-name pattern; Lambda function configured with active tracing. |
| **Budgets** | Monthly USD threshold (default $50) with ACTUAL @ 80% and FORECASTED @ 100% notifications; cost-allocation tag filter pinned to `Project$aws-bedrock-iac-reference`. |

### Graph-aware retrieval context (shipped)

**Pattern A — Bedrock + Neptune Serverless + S3 + RDS PostgreSQL (relational only).** This release ships the Neptune Serverless cluster:

- 1.0–4.0 NCU serverless scaling
- KMS-encrypted storage
- IAM database authentication
- Audit logging exported to CloudWatch
- 7-day automated backup retention
- Deletion protection enabled

The relational store (RDS PostgreSQL) is documented as a v2 follow-on. The composition deviation block in [`plans/canonical/manifest.json`](./plans/canonical/manifest.json) records the chosen pattern + the explicitly excluded forbidden compositions (Pinecone, OpenSearch, Aurora Serverless v2 + DynamoDB, ECS/Fargate, FastAPI, Pulumi as primary).

### IaC tool

**Terraform.** Pulumi and CDK remain noted as alternatives; no head-to-head benchmark ships here.

## v2 deferral list

Out of scope for v1, deferred to a future release:

- Live AWS deployment (anti-claim at every version).
- Multi-region or multi-AZ HA (single-region, two-AZ default at v1).
- Multi-account organization deployment.
- Cross-region replication.
- API Gateway + Cognito auth surface.
- ECS / EKS workload hosting (Lambda primary at v1).
- Step Functions orchestration.
- Kinesis / EventBridge event-driven Bedrock invocation.
- S3 event notifications (no consumer pipeline at v1).
- Full secret-rotation IaC (Parameter Store / Secrets Manager mention only at v1).
- Lambda code-signing IaC (signing profile + key management deferred).
- Lambda DLQ wiring (Lambda is dry-run-only at v1).
- Production-grade alerting (recommendation in [`docs/operations.md`](./docs/operations.md); full alarm IaC is v2).
- Custom model fine-tuning IaC.
- Internationalization or multi-region prompt translation.
- Bedrock Knowledge Bases or Agents (Guardrails was the recommended-default managed feature; KB / Agents acceptable alternatives at a future iteration).
- RDS PostgreSQL relational store (Pattern A's relational lane).

## Open decisions for future releases

- When live deployment becomes appropriate, the Tier-5 contract gets its own packet — never quietly added to this one.
- Bedrock Knowledge Bases vs Agents (the alternative managed features documented in [`docs/bedrock-surface.md`](./docs/bedrock-surface.md)) — packet decision when the surface is needed.
- Pattern B (Apache AGE on RDS) availability documented in [`docs/graph-context.md`](./docs/graph-context.md) as the alternative composition for environments where Neptune Serverless is constrained.

## v1 verification surface

`make smoke` checks file structure + dry-run-artifact presence. `make validate` proves Terraform validate passes. `make canonical` regenerates every file under `plans/canonical/` against the placeholder profile. A reviewer with no prior context, on a 16 GB laptop with no AWS credentials configured, can clone, install Terraform + tfsec + checkov, and run `make canonical` in <10 minutes wall-clock.
