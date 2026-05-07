# Architecture

This release ships a Bedrock-anchored AWS reference architecture as Terraform IaC. Six composed modules: `network`, `storage`, `observability`, `cost`, `bedrock`, and `graph`. The top-level `terraform/main.tf` orchestrates them.

## Diagram

```
                ┌──────────────────────────────────────────────────────────┐
                │                     AWS Region (us-east-1)               │
                │                                                          │
   ┌──────┐     │   ┌──────────────────── VPC (private only) ───────────┐  │
   │Caller│ ──▶ │   │                                                   │  │
   └──────┘     │   │   ┌─Lambda───────┐                                │  │
                │   │   │ - X-Ray      │ ──HTTPS──▶ ┌──────────────┐    │  │
                │   │   │ - exec role  │            │ Bedrock      │    │  │
                │   │   │ - boundary   │            │ Runtime VPCE │ ──▶│  │
                │   │   │ - concurrency│            └──────────────┘    │  │
                │   │   │   cap = 5    │                                │  │
                │   │   └──────────────┘ ──────────▶ ┌──────────────┐   │  │
                │   │                                │ Guardrails   │   │  │
                │   │                                │ - filters    │   │  │
                │   │                                │ - topics     │   │  │
                │   │                                │ - PII        │   │  │
                │   │                                └──────────────┘   │  │
                │   │                                                   │  │
                │   │   VPC endpoints (interface): Bedrock runtime,     │  │
                │   │   KMS, CloudWatch Logs                            │  │
                │   │   VPC endpoint (gateway):    S3                   │  │
                │   │                                                   │  │
                │   │                                ┌──────────────┐   │  │
                │   │   ──────────────────────────▶  │ Neptune      │   │  │
                │   │                                │ Serverless   │   │  │
                │   │                                │ - audit log  │   │  │
                │   │                                │ - 7d backup  │   │  │
                │   │                                │ - KMS-encr   │   │  │
                │   │                                └──────────────┘   │  │
                │   └───────────────────────────────────────────────────┘  │
                │                                                          │
                │   ┌─S3─────────┐    ┌─S3 logs──────┐  ┌─CloudWatch──┐    │
                │   │ KMS-encr   │ ──▶│ KMS-encr     │  │ Lambda logs │    │
                │   │ TLS-only   │    │ TLS-only     │  │ Bedrock logs│    │
                │   │ versioned  │    │ 365d expiry  │  │ VPC flow    │    │
                │   │ public=blk │    │ public=blk   │  │ 365d ret    │    │
                │   └────────────┘    └──────────────┘  └─────────────┘    │
                │                                                          │
                │   ┌─KMS──────────┐  ┌─AWS Budgets────────────┐           │
                │   │ CMK rotation │  │ $50/mo ACTUAL @ 80%    │           │
                │   │ explicit pol │  │       FORECASTED @ 100%│           │
                │   └──────────────┘  └────────────────────────┘           │
                └──────────────────────────────────────────────────────────┘
```

## Composition discipline

This release deliberately avoids cloning any private cloud-architecture composition. Specifically, this IaC does **not** combine Pinecone, OpenSearch, or Aurora Serverless v2 + DynamoDB persistence in the way the forbidden private composition does. Pulumi is not the primary IaC tool (Terraform is); ECS/Fargate is not the workload host (Lambda is); FastAPI is not part of the v1 scope. See [`graph-context.md`](./graph-context.md) for the explicit composition deviation block.

The composition deviation rule + the chosen Pattern A (Bedrock + Neptune Serverless + S3 + RDS PostgreSQL relational only) is recorded in [`../plans/canonical/manifest.json#composition_deviation`](../plans/canonical/manifest.json).

## Out of scope

This repo does not implement retrieval evaluation (a sibling repo owns that lane). It does not implement an agent runtime (another sibling repo owns that lane). It does not implement an engineering-enablement field kit. It is **not** the deployment home for `production-rag-eval-harness` or `agent-runtime-observability`. Cross-repo deployment is not part of any version of this repo.
