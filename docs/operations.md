# Operations

The v1 release ships explicit operations artifacts. This document describes the contract; the implementation packet provides the IaC at v1.

## Logging

- **CloudWatch log groups** with explicit retention. Log group names follow a documented convention.
- **Encryption** — log group encryption uses the CMK from `terraform/storage/kms.tf`.
- **Structured logging schema** — JSON log lines with documented field names; correlation IDs propagated from the upstream caller through the Lambda function and into the Bedrock invocation request.

## Tracing

- **X-Ray tracing** on Lambda + Bedrock invocation.
- **Trace context propagation** — incoming request trace context carried through the Lambda handler into the Bedrock invocation; trace IDs visible end-to-end.

## Backup and recovery

- **S3 versioning** — enabled on every bucket. Cross-region replication is v2, not v1.
- **RDS automated backups** (if RDS is in the v1 composition) — enabled with a documented retention period.
- **Disaster recovery** — RPO and RTO targets documented; production-grade DR runbooks are v2.

## Alerting

- v1 ships a recommendation only; full alarm IaC is v2.
- Recommended alarms (for the v1 implementation packet to consider): Lambda error rate, Bedrock invocation failures, budget threshold exceeded, CloudWatch log ingestion anomalies.

## Tagging convention

- All taggable resources carry the cost-allocation tag set defined in `terraform/cost/tags.tf` at v1.
- Tag keys follow a documented convention; the implementation packet specifies the keys.

## v0 status

No real operational telemetry at v0 (no real log groups, no real X-Ray traces, no real alarms, no real backups). The Makefile's targets do not run anything at v0; each prints v0 status and exits non-zero.
