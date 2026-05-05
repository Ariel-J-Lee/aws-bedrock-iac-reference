# Graph-aware retrieval context

This repo is a cloud / IaC reference, not a retrieval-quality harness. Graph-aware retrieval *context* belongs here as one optional supported pattern; retrieval *evaluation* (recall@k, MRR, retrieval-mode comparison) belongs in the sibling `production-rag-eval-harness` repo and explicitly does not appear in this repo's surface.

## Where graph-aware retrieval context belongs at v1

One optional graph-backend module under `terraform/graph/`. The v1 implementation packet picks one of two compliant compositions; both deviate from the forbidden private composition pattern.

### Pattern A — Neptune Serverless

Composition: **Bedrock + Neptune Serverless + S3 + RDS PostgreSQL (relational only)**.

- Canonical recommendation; carries the strongest graph-aware signal in this architecture.
- Neptune is the graph backend; RDS PostgreSQL is the relational store, **not** a graph store.
- File at v1: `terraform/graph/neptune.tf`.
- Excludes: Pinecone, OpenSearch, Aurora Serverless v2 + DynamoDB combination, ECS/Fargate-based workload dispatch, FastAPI as API surface.

### Pattern B — Apache AGE on RDS

Composition: **Bedrock + RDS PostgreSQL with Apache AGE extension + S3**.

- Cheaper to dry-run; eliminates Neptune-specific surface.
- Apache AGE is a PostgreSQL extension that adds graph capabilities to a single relational store.
- File at v1: `terraform/graph/age_on_rds.tf`.
- Excludes: Neptune entirely, Pinecone, OpenSearch, the same forbidden composition as Pattern A.

## Composition deviation rule

Either Pattern A or Pattern B satisfies the deviation rule from the project's IP-boundary policy: a public reference architecture that mirrors the forbidden private cloud composition is not permitted. The implementation packet records the deviation rationale in `plans/canonical/manifest.json` (`composition_deviation` block) and cites it in the child-PR commit message.

The v1 implementation packet must **not** ship:

- Pinecone in any role
- OpenSearch in any role
- Pulumi as the primary IaC tool (Terraform is primary; alternatives noted only in [`../ROADMAP.md`](../ROADMAP.md), not benchmarked here)
- ECS / Fargate as the workload host (Lambda is primary at v1)
- FastAPI as an API surface (no API surface at v1)
- The full five-component combination of any forbidden private composition

## Where graph-aware retrieval context does NOT belong

- No retrieval-quality eval, no recall@k, no MRR, no retrieval-mode comparison — those live in `production-rag-eval-harness`.
- No graph-traversal benchmarking.
- No multi-hop graph query demonstration as part of the repo's headline value.
- No corpus committed to this repo. If the chosen graph module references entity / relation data, paths and URLs are documented at v1 in `data/DATA-SOURCE.md`; the actual data lives elsewhere (sibling repo or a public dataset).
- No language / framework comparison for graph traversal — the IaC ships the backend; application code that uses it is out of scope.

## v0 status

`terraform/graph/` ships only a README at v0 (no `.tf` stub). The Pattern A vs Pattern B choice is a v1 implementation-packet decision; the implementation packet adds either `neptune.tf` or `age_on_rds.tf` (not both) plus the deviation note in the manifest.
