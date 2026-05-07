# Graph-aware retrieval context

This repo is a cloud / IaC reference, not a retrieval-quality harness. Graph-aware retrieval *context* belongs here as one optional supported pattern; retrieval *evaluation* (recall@k, MRR, retrieval-mode comparison) belongs in the sibling `production-rag-eval-harness` repo and explicitly does not appear in this repo's surface.

## What ships at v1

**Pattern A — Bedrock + Neptune Serverless + S3 + RDS PostgreSQL (relational only).**

This release ships the Neptune Serverless cluster under `terraform/graph/`:

- `aws_neptune_subnet_group` — spans the two private subnets
- `aws_security_group` — HTTPS ingress on port 8182 from the Lambda SG only
- `aws_neptune_cluster` — engine `neptune`, serverless v2 scaling 1.0–4.0 NCU, storage encrypted with the CMK, IAM database authentication enabled, audit logging exported to CloudWatch, 7-day backup retention, deletion protection enabled, copy_tags_to_snapshot enabled
- `aws_neptune_cluster_instance` — instance class `db.serverless`

The relational store (RDS PostgreSQL) is documented as a v2 follow-on. Pattern A's full composition is "Bedrock + Neptune Serverless + S3 + RDS PostgreSQL relational only"; the v1 release ships the first three (Bedrock invocation IAM + Bedrock Guardrails + Lambda harness + Neptune Serverless + the existing S3 buckets) and defers the relational lane.

## Alternative composition (not shipped at v1)

**Pattern B — Bedrock + RDS PostgreSQL with Apache AGE extension + S3.** Cheaper to dry-run; eliminates Neptune-specific surface. Pattern B is the documented fallback if Neptune Serverless dry-run becomes constrained in the reviewer's environment. Switching to Pattern B at a future iteration would replace the `terraform/graph/main.tf` Neptune resources with an `aws_rds_cluster` + Apache AGE extension; the rest of the repository (Bedrock, IAM, S3, KMS, observability, cost) is composition-independent.

## Composition deviation rule

Pattern A satisfies the deviation rule from the project's IP-boundary policy: a public reference architecture that mirrors the forbidden private cloud composition is not permitted. The v1 implementation explicitly does NOT ship:

- **Pinecone** in any role
- **OpenSearch** in any role
- **Pulumi** as the primary IaC tool (Terraform is primary; alternatives noted in [`../ROADMAP.md`](../ROADMAP.md), not benchmarked here)
- **ECS / Fargate** as the workload host (Lambda is primary)
- **FastAPI** as an API surface (no API surface at v1)
- The full five-component combination of any forbidden private composition

The composition deviation block in [`../plans/canonical/manifest.json`](../plans/canonical/manifest.json) records the chosen pattern and the explicitly excluded compositions.

## Where graph-aware retrieval context does NOT belong

- No retrieval-quality eval, no recall@k, no MRR, no retrieval-mode comparison — those live in `production-rag-eval-harness`.
- No graph-traversal benchmarking.
- No multi-hop graph query demonstration as part of the repo's headline value.
- No corpus committed to this repo.
- No language / framework comparison for graph traversal — the IaC ships the backend; application code that uses it is out of scope.

## Reviewer notes

The Neptune cluster's IAM database authentication mode means a deployable build's Lambda would use SigV4-signed HTTPS requests to the cluster endpoint, not username/password credentials. The IAM permissions surface for that auth mode is intentionally NOT shipped at v1 (the reference Lambda is dry-run-only); a future packet that wires runtime queries adds the per-vertex / per-label IAM grants Neptune supports.
