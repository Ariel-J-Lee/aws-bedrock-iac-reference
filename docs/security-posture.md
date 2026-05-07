# Security posture

This release ships explicit security artifacts. The contract is documented below; the IaC ships in `terraform/`; the captured `tfsec` and `checkov` outputs ship under `plans/canonical/`.

## IAM

- **Bedrock invocation role** — least-privilege, scoped to `bedrock:InvokeModel`, `bedrock:Converse`, `bedrock:ApplyGuardrail` and the streaming variants over `anthropic.claude-3-5-sonnet-20241022-v2:0`. Resource pins exactly two ARNs (the foundation-model ARN and the Guardrail ARN) — no wildcards on Bedrock actions.
- **Lambda execution role** — separate role; permissions limited to S3 GetObject/PutObject (data bucket only), KMS Decrypt/GenerateDataKey/DescribeKey on the CMK, CloudWatch Logs CreateLogStream/PutLogEvents on the two named log groups, and the EC2 network-interface + X-Ray PutTraceSegments/PutTelemetryRecords actions that AWS does not let scope below `Resource: "*"`. The wildcard-resource exceptions are documented inline as `#checkov:skip` comments and in `plans/canonical/manifest.json#scanner_status.checkov.suppressions`.
- **Permission boundary** — applied to the Lambda execution role. The boundary policy is the upper cap; the inline policy is the actual grant. Both are byte-identical at v1 (a future iteration may shrink the inline policy below the boundary).
- **No IAM users.** All access via roles.

## Encryption

- **At rest** — customer-managed KMS key (CMK) for S3 contents and CloudWatch log groups. Explicit key policy: account root + the CloudWatch Logs service grant scoped via `kms:EncryptionContext:aws:logs:arn` to the `/aws/lambda/{name_prefix}-*` log group ARN. Key rotation enabled; 30-day deletion window.
- **In transit** — TLS-only S3 bucket policy on both the data bucket and the access-logs bucket. The bucket policy denies any `s3:*` request when `aws:SecureTransport == false`.
- **Lambda environment variables** — encrypted at rest with the same CMK (the Lambda role has Decrypt grants).

## Network

- **VPC** — private subnets only across two AZs. No NAT gateway in the v1 default (cost). Egress to AWS services flows through VPC endpoints.
- **VPC endpoints** — Interface endpoints for Bedrock runtime, KMS, and CloudWatch Logs (private DNS enabled). Gateway endpoint for S3 (cheaper than the interface form).
- **Security groups** — explicit ingress and egress; default-deny posture. The Lambda SG has HTTPS egress only to the VPC CIDR (the VPCE security group accepts HTTPS ingress from the Lambda SG only). The default VPC security group is explicitly locked closed via `aws_default_security_group` with no rules.
- **VPC flow logs** — enabled to a dedicated CloudWatch log group with 365-day retention, encrypted by the CMK. Captures ALL traffic (accept + reject) so a reviewer can audit east-west flows.

## S3 cloud hygiene

- **Versioned** on both buckets.
- **Public-access-block** enabled (block_public_acls + block_public_policy + ignore_public_acls + restrict_public_buckets) on both buckets.
- **Server-side encryption** with the CMK; bucket-key enabled to reduce KMS-API cost.
- **Server access logging** — the data bucket logs to the access-logs bucket. The access-logs bucket itself is the terminal logging tier (self-logging would be circular). Documented as a tfsec inline ignore with rationale.
- **Lifecycle rules** — data bucket: 90-day non-current-version expiration + 7-day incomplete-multipart abort. Access-logs bucket: 365-day expiration + 30-day non-current-version expiration + 7-day incomplete-multipart abort.

## Cloud hygiene (general)

- No IAM users (roles only).
- No plaintext secrets in code, configs, or commits.
- No public S3 buckets; public-access-block enabled on every bucket.
- No `Resource: "*"` wildcards except where the AWS API does not support resource-level permissions (EC2 network-interface APIs, X-Ray put-* APIs); each is documented as a `#checkov:skip` with rationale and recorded in the manifest.
- All taggable resources carry the cost-allocation tag set (`Project`, `Environment`, `Owner`, `Lifecycle`).

## Bedrock Guardrails

- Content-filtering policy: HIGH on violence/hate/sexual/misconduct/prompt-attack; MEDIUM on insults.
- Denied-topics list: `PrivateCustomerData`, `FinancialAdvice` (each with 2 examples per the AWS API).
- PII redaction: EMAIL/PHONE anonymized; SSN / credit-card blocked.
- Profanity managed word list.
- See [`bedrock-surface.md`](./bedrock-surface.md) for the full configuration table.

## Validation at v1

- `tfsec` runs and produces output at [`../plans/canonical/tfsec.txt`](../plans/canonical/tfsec.txt). 0 critical / 0 high / 0 medium / 0 low. 1 ignored (the access-logs-bucket self-logging exception).
- `checkov` runs and produces output at [`../plans/canonical/checkov.txt`](../plans/canonical/checkov.txt). 128 passed / 0 failed / 11 documented skips. Every skip is recorded in [`../plans/canonical/manifest.json`](../plans/canonical/manifest.json) with a per-rule rationale.

## Suppression discipline

Failures are fixed in IaC, not suppressed via inline comments — except where the AWS API surface or the v1 contract makes the finding inapplicable. Every inline suppression carries a rationale comment AND is mirrored in the manifest's `scanner_status.<scanner>.suppressions` block. A reviewer can audit the suppression list without walking every file.
