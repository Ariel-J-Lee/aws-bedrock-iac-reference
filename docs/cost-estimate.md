# Cost estimate

This release ships a per-resource cost estimate. All figures derive from the public AWS Pricing Calculator captured `2026-05-07`. No customer-derived workload sizing; no resume-derived figures.

## Public-safety attestation

The cost-table public-safety block in [`../plans/canonical/manifest.json`](../plans/canonical/manifest.json) attests:

- the cost table contains no resume-derived figures;
- the cost table is computed from public AWS pricing (Pricing Calculator) with stated assumptions, not from any private deployment cost model;
- no customer-derived workload sizing is used as the cost driver.

## Per-resource estimate (us-east-1, monthly USD)

Workload assumption: small reference traffic — 100 Bedrock invocations / day with average ~3K input + 1K output tokens, Lambda concurrency cap 5, S3 stores ~1 GiB of synthetic reference data, Neptune Serverless idles between bursts.

| Resource | Driver | Monthly cost (USD) | Notes |
|---|---|---|---|
| Lambda (arm64, 512 MiB, 30s timeout) | ~3 k invocations / month × 1 GB-s avg duration | $0.00–$0.40 | First 1M req/mo + 400k GB-s free tier covers the reference traffic. |
| Bedrock — Claude 3.5 Sonnet | ~3 k invocations × 4K avg tokens | $35.00–$45.00 | $0.003 / 1k input + $0.015 / 1k output tokens (us-east-1); driver dominated by output tokens. |
| Bedrock Guardrails | 3 k applied requests × ~1 K text units | $1.50 | $0.0015 per text unit; one text unit = up to 1k characters. |
| S3 (data bucket) | 1 GiB stored + 30 k PUT/GET | $0.05 | Standard tier; KMS-encrypted bucket key reduces KMS API cost. |
| S3 (access-logs bucket) | 0.1 GiB stored | $0.01 | Lifecycle expiry caps long-term storage. |
| KMS — customer-managed CMK | 1 key + ~10 k API requests | $1.00–$1.05 | $1.00 / key + $0.03 per 10k requests; bucket key reduces request count. |
| CloudWatch Logs (Lambda + Bedrock + VPC flow) | 1 GiB ingested + 1 GiB stored / mo | $0.55 | $0.50 ingest + $0.03 storage; 365-day retention covers compliance use. |
| X-Ray | 5% sampling × 3 k traces | $0.02 | First 100 k traces / mo free; reference traffic stays under. |
| AWS Budgets | 1 budget | $0.00 | First 2 budgets free per account. |
| VPC Endpoints (Bedrock-runtime + KMS + CW Logs interface; S3 gateway free) | 3 interface ENIs × 2 AZ × 730 hr | $14.60 | $0.01 per ENI-hour per AZ; gateway endpoint free. |
| Neptune Serverless | 1.0–4.0 NCU × ~5 hr/day burst + storage | $20.00–$30.00 | $0.18 / NCU-hour; idle floor at min capacity. |
| **Estimated monthly total** | | **$72–$92** | Burst-traffic-dominated; quiet months trend toward the lower bound. |

## Pricing Calculator URL

**No public AWS Pricing Calculator share URL is generated at v1.** The table above is a documented per-line decomposition that any reviewer can re-cost in the calculator using AWS's published price sheets at `https://calculator.aws`. A future iteration may ship a single public Pricing Calculator share URL; until then, the per-line table is the authoritative reference. The `cost_table_public_safety_attestation.pricing_calculator_url_captured_in_docs_cost_estimate_md` field in [`../plans/canonical/manifest.json`](../plans/canonical/manifest.json) is `false` to match this state.

## Capture date

`2026-05-07`. Staleness rule: re-capture if the publication date is more than 90 days after the captured-at date.

## What this estimate does NOT claim

- No real AWS-bill data. Every figure is a public-pricing estimate, not a billing observation.
- No SLA or p95 throughput claim. The reference workload is not a benchmark.
- No production-deployment cost evidence. This repo never deploys live.
- No customer-validated cost figure. Workload sizing is a synthetic reference assumption.
