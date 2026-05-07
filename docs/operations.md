# Operations

This release ships explicit operations artifacts. The contract is documented here; the IaC ships in `terraform/observability/` and `terraform/network/`.

## CloudWatch log groups

| Log group | Purpose | Retention |
|---|---|---|
| `/aws/lambda/{name_prefix}-bedrock-invoker` | Lambda function logs | 365 days |
| `/aws/bedrock/{name_prefix}-invocations` | Bedrock invocation audit log | 365 days |
| `/aws/vpc/{name_prefix}-flow` | VPC flow logs (ALL traffic types) | 365 days |

All three log groups are encrypted with the customer-managed KMS key (CMK).

## Structured logging schema

Application logs from the Lambda are emitted via `logging` with the AWS-managed JSON log format (Lambda 2024+ feature). The expected structure:

```json
{
  "timestamp": "2026-05-07T12:00:00.000Z",
  "level": "INFO",
  "requestId": "<aws-request-id>",
  "message": {
    "event": "bedrock.invoke.requested",
    "model_id": "anthropic.claude-3-5-sonnet-20241022-v2:0",
    "guardrail_id": "<guardrail-id>",
    "guardrail_version": "1",
    "region": "us-east-1"
  }
}
```

Application log level: INFO. System log level: WARN.

## X-Ray tracing

The Lambda function is configured with active tracing. A custom sampling rule (`{name_prefix}-lambda-bedrock`) reservoir-samples 1 trace per second and then fixed-rate samples 5% — appropriate for a reference workload's burst traffic.

Trace context propagation: the Bedrock SDK (boto3) automatically segments Bedrock calls under the active X-Ray trace when running inside Lambda's active-tracing mode. A real deployable build of this module's Lambda would benefit from the propagation without further IaC.

## VPC flow logs

VPC flow logs are enabled for the VPC, capturing ALL traffic (accept + reject) at 60-second aggregation. Flow log entries land in the dedicated CloudWatch log group above. The flow-log delivery role is scoped to write only to the named log group.

## Backup and recovery posture

- **S3 versioning** enabled on both buckets; non-current-version expiration via lifecycle rules.
- **Neptune backups** retained for 7 days; copy_tags_to_snapshot enabled; deletion protection enabled.
- **No cross-region replication** at v1 (anti-claim for this release; v2 deferral).
- **No multi-region failover** at v1 (anti-claim; v2 deferral).

## Provider configuration for dry-run

The AWS provider in `terraform/main.tf` is configured with:

- `skip_credentials_validation = true`
- `skip_region_validation = true`
- `skip_metadata_api_check = true`
- `skip_requesting_account_id = true`

Combined with mock environment credentials (`AWS_ACCESS_KEY_ID=mock_access_key` etc.) and `AWS_EC2_METADATA_DISABLED=true`, `terraform plan` runs against a placeholder profile without contacting AWS. The deterministic placeholder account-id `012345678901` propagates into ARNs in the captured plan.

## Alerting

- **AWS Budgets** notifications: ACTUAL @ 80% and FORECASTED @ 100% of the monthly threshold. Subscriber address is `budget-alerts@example.invalid` at v1 (a deployable build replaces with a real address).
- **Recommended additional alarms** (not shipped at v1; v2 deferral): Lambda error-rate, Bedrock throttling, Neptune CPU/storage, CloudWatch Logs ingestion volume.

## v1 verification surface

- `make smoke` — file structure + dry-run-artifact contract
- `make validate` — `terraform validate` (Tier 3 floor)
- `make plan` — `terraform plan` against the placeholder profile
- `make tfsec` / `make checkov` — security scanners
- `make canonical` — refresh every artifact under `plans/canonical/`
