# Security posture

The v1 release ships explicit security artifacts. This document describes the contract; the implementation packet provides the IaC at v1.

## IAM

- **Bedrock invocation role** — least-privilege, scoped to `bedrock:InvokeModel` (and/or Converse API) over a stated model family. No `Resource: "*"` wildcards. Conditions tighten the principal to the Lambda execution role.
- **Lambda execution role** — least-privilege; permissions limited to the AWS resources the Lambda function reads or writes. Permission boundary applied.
- **Per-service roles** — separate roles for KMS access, S3 access where applicable. No shared "god-role."
- **No IAM users.** All access via roles.

## Encryption

- **At rest** — customer-managed KMS keys (CMKs) for S3 contents and CloudWatch log groups. Explicit key policies; no blanket grants.
- **In transit** — TLS-only bucket policies on S3; the bucket policy denies non-HTTPS requests.
- **Secrets** — Parameter Store / Secrets Manager mention only at v1; full rotation IaC is v2.

## Network

- **VPC** — private subnets only. No NAT gateway in the v1 default (cost). Egress to AWS services via VPC endpoints.
- **VPC endpoints** — Bedrock (interface), S3 (gateway), CloudWatch Logs (interface), KMS (interface).
- **Security groups** — explicit ingress and egress rules. Default-deny posture.

## Cloud hygiene

- No IAM users (roles only).
- No plaintext secrets in code, configs, or commits.
- No public S3 buckets; public-access-block enabled on every bucket.
- No `Resource: "*"` wildcards.
- All taggable resources carry the cost-allocation tag set.

## Bedrock Guardrails (if Guardrails is the chosen managed feature)

- Content-filtering policy with documented categories and thresholds.
- Denied-topics list with rationale.
- PII redaction patterns where applicable.

## Validation at v1

- `tfsec` runs and produces output committed under `plans/canonical/tfsec.txt`. Failures are fixed in IaC, not suppressed via inline comments unless rationale is documented.
- `checkov` runs and produces output committed under `plans/canonical/checkov.txt`. Same suppression discipline.

## v0 status

No real `tfsec` or `checkov` output at v0. The Makefile's `tfsec` and `checkov` targets are non-tricked: each prints v0 status and exits non-zero so CI cannot be tricked into a green light without real implementation.
