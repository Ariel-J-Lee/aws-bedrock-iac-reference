# Architecture

The v1 release ships a Bedrock-anchored AWS reference architecture as Terraform IaC. The architectural idea, in plain prose:

A Lambda function (deployed in private VPC subnets, with VPC endpoints to AWS services) invokes a Bedrock model on behalf of an upstream caller. The Lambda execution role is least-privilege, scoped to `bedrock:InvokeModel` over a stated model family plus the explicit AWS resources the function reads or writes. Outputs flow through a Bedrock managed feature for governance — Guardrails (recommended default for v1), Knowledge Bases, or Agents — before any tool call or downstream action. Storage is an S3 bucket with public-access-block enabled, server-side encryption using a customer-managed KMS key, and a TLS-only bucket policy. CloudWatch log groups carry retention; X-Ray tracing covers the Lambda + Bedrock invocation path. AWS Budgets enforces cost discipline; cost-allocation tags are applied across all resources.

If a graph-aware retrieval pattern is included, the v1 implementation picks one of the two compliant compositions documented in [`graph-context.md`](./graph-context.md): Pattern A (Bedrock + Neptune Serverless + S3 + RDS PostgreSQL relational only) or Pattern B (Bedrock + RDS PostgreSQL with Apache AGE + S3).

## Diagram posture

There is no diagram at v0. A diagram lands at v1 once Tier-4 dry-run evidence makes it accurate; a diagram before evidence risks misrepresenting the implementation.

## Composition discipline

The v1 implementation deliberately avoids cloning any private cloud-architecture composition. Specifically, the v1 IaC does not combine Pinecone, OpenSearch, or Aurora Serverless v2 + DynamoDB persistence in the way the forbidden private composition does. Pulumi is not the primary IaC tool at v1 (Terraform is primary); ECS/Fargate is not the workload host at v1 (Lambda is primary at v1); FastAPI is not part of the v1 scope. See [`graph-context.md`](./graph-context.md) for the explicit composition deviation patterns.

## Out of scope

This repo does not implement retrieval evaluation (a sibling repo owns that lane). It does not implement an agent runtime (another sibling repo owns that lane). It does not implement an engineering-enablement field kit. It is **not** the deployment home for `production-rag-eval-harness` or `agent-runtime-observability`. Cross-repo deployment is not part of any version of this repo.
