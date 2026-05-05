# Graph backend

> **v0 PLACEHOLDER.** This directory's real content arrives at v1 in a future implementation packet. The empty state is intentional and is not evidence.

The v1 implementation picks one of two compliant compositions documented in [`../../docs/graph-context.md`](../../docs/graph-context.md):

- **Pattern A** — `neptune.tf` declares Neptune Serverless as the graph backend. Composition: Bedrock + Neptune Serverless + S3 + RDS PostgreSQL (relational only).
- **Pattern B** — `age_on_rds.tf` declares Apache AGE as a PostgreSQL extension on RDS. Composition: Bedrock + RDS PostgreSQL with Apache AGE + S3.

Both patterns deliberately deviate from the forbidden private composition pattern documented in `docs/graph-context.md`. v0 ships neither stub file; the choice is a v1 implementation-packet decision.
