# Roadmap

## Tier ladder

- **v0** (this commit): Tier 1 — Static Trace. Controlled scaffold only.
- **v1**: **Tier 4 dry-run preferred / Tier 3 (validate-only) acceptable floor.** No live AWS deployment at any version.
- Tier 5 (live runtime against deployed system) and Tier 6 (customer-visible proof) are **anti-claims** for this repo at every version.

## v1 release contract surface

The v1 implementation must include:

### Bedrock surface (minimum)

1. **Model invocation** — IAM role scoped for `bedrock:InvokeModel` over a stated model family. Region pinned (`us-east-1` recommended default with model-availability caveat).
2. **At least one of: Guardrails, Knowledge Bases, Agents/action groups.** Default recommendation: **Guardrails** (lowest IaC surface, highest governance signal, no corpus dependency).

### Supporting AWS surface (required)

| Surface | Minimum v1 shape |
|---|---|
| **IAM** | Least-privilege role; separate Lambda execution role; explicit allow/deny lists; no `Resource: "*"` wildcards; permission boundaries on principal roles. |
| **KMS** | Customer-managed CMKs for at-rest encryption. Explicit key policies. |
| **VPC** | Private subnets + VPC endpoints for Bedrock, S3, CloudWatch Logs, KMS. No NAT gateway in the v1 default. Security groups with explicit ingress/egress. |
| **S3** | Versioned buckets, TLS-only via bucket policy, server-side encryption with the CMK, public-access-block enabled. |
| **CloudWatch** | Log groups with explicit retention; structured logging schema documented in `docs/operations.md`. |
| **X-Ray** | Tracing on Lambda + Bedrock calls. Trace context propagation documented. |
| **Budgets / cost** | Budget alert IaC stanza; cost-allocation tags applied across all resources; per-resource cost estimate with Pricing Calculator URL. |

See [`docs/bedrock-surface.md`](./docs/bedrock-surface.md), [`docs/security-posture.md`](./docs/security-posture.md), [`docs/cost-estimate.md`](./docs/cost-estimate.md), and [`docs/operations.md`](./docs/operations.md).

### Graph-aware retrieval context (one optional pattern)

The v1 implementation picks one of two compliant compositions documented in [`docs/graph-context.md`](./docs/graph-context.md):

- **Pattern A** — Bedrock + Neptune Serverless + S3 + RDS PostgreSQL (relational only). Canonical recommendation; carries the strongest graph-aware signal.
- **Pattern B** — Bedrock + RDS PostgreSQL with Apache AGE extension + S3. Cheaper to dry-run; eliminates Neptune-specific surface.

Both patterns deliberately deviate from any private composition pattern. The implementation packet records the deviation rationale in `plans/canonical/manifest.json` and in `docs/graph-context.md`.

### IaC tool

**Terraform** is the primary recommendation. Pulumi and CDK are noted as alternatives, not benchmarked against Terraform in v1; no head-to-head comparison ships in this repo. The `pulumi/` tree is not at v0 and is not in scope for v1.

## v2 deferral list

Out of scope for v0 and v1:

- Live AWS deployment (Tier 5 or Tier 6 claims) — anti-claim at every version.
- Multi-region or multi-AZ HA (single region/AZ default at v1).
- Multi-account organization deployment.
- Cross-region replication.
- API Gateway + Cognito auth surface.
- ECS / EKS workload hosting (Lambda primary at v1).
- Step Functions orchestration.
- Kinesis / EventBridge event-driven Bedrock invocation.
- Full secret-rotation IaC (Parameter Store / Secrets Manager mention only at v1).
- Production-grade alerting (recommendation in `docs/operations.md`; full alarm IaC is v2).
- Custom model fine-tuning IaC.
- Internationalization or multi-region prompt translation.

## Open decisions (the implementation packet must resolve before publication)

- **Tier target**: Tier 4 dry-run preferred; Tier 3 floor acceptable per merged release contract.
- **Bedrock feature subset**: default Guardrails; Knowledge Bases or Agents acceptable alternatives.
- **Graph backend**: default Pattern A (Neptune Serverless); Pattern B (Apache AGE on RDS) for environments where Neptune dry-run is constrained.
- **Region default**: `us-east-1`; document Bedrock model-availability caveat.
- **Lambda concurrency cap default**: implementation-packet decision.
- **Backup posture**: RDS automated backups recommended; S3 versioning recommended; cross-region replication is v2.

## v0 status

`make smoke` is the only target that does real work at v0. Every other Makefile target (`validate`, `plan`, `tfsec`, `checkov`) prints v0 status and exits with non-zero so CI cannot be tricked into a green light without real implementation.
