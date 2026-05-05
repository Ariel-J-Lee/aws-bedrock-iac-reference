# Cost estimate

> **v0 PLACEHOLDER.** No real cost numbers at v0. The v1 implementation packet ships the per-resource cost table with Pricing Calculator URL and capture date; the schema is documented below so the implementation packet has the structure ready.

## Expected schema (when populated at v1)

| Resource | Driver | Estimated monthly cost (USD) | Notes |
|---|---|---|---|
| Lambda invocations | invocation count + duration | (filled at v1) | Concurrency cap recommended |
| Bedrock model invocation | tokens in + tokens out | (filled at v1) | Cache hit rate documented |
| S3 storage | size + request count | (filled at v1) | Versioned bucket |
| KMS | API requests + key count | (filled at v1) | Customer-managed CMK |
| CloudWatch logs | ingestion + storage | (filled at v1) | Retention configured |
| X-Ray | trace count | (filled at v1) | |
| Budgets | static | (filled at v1) | Threshold + percentage triggers |
| (Pattern A only) Neptune Serverless | Neptune Capacity Units (NCU) + storage | (filled at v1) | Serverless pricing model |
| (Pattern B only) RDS PostgreSQL with Apache AGE | instance hours + storage | (filled at v1) | Single-AZ default |

## Pricing Calculator URL

(filled at v1 with a public AWS Pricing Calculator URL captured at the v1 publication date)

## Capture date

(filled at v1; staleness rule: re-capture if the publication date is more than 90 days after the captured-at date)

## Cost-estimate public-safety attestation (v1)

The v1 implementation packet attests in `plans/canonical/manifest.json` that:

- the cost table contains no resume-derived figures;
- the cost table is computed from public AWS pricing (Pricing Calculator) with stated assumptions, not from any private deployment cost model;
- no customer-derived workload sizing is used as the cost driver.

## v0 status

No cost numbers at v0. No Pricing Calculator URL at v0. The structural schema above is forward-looking; its rows will be filled when the v1 implementation packet ships the IaC and runs the dry-run.
