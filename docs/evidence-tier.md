# Evidence tier

This repository explicitly states the evidence tier of every release. The honesty discipline is load-bearing: a release at Tier 1 does not claim Tier 4 evidence; a release at Tier 4 dry-run does not claim Tier 5 evidence; Tier 5 (live deployment) and Tier 6 (customer-visible proof) are anti-claims at every version of this repo.

## Tier definitions (used here)

- **Tier 1 — Static Trace.** Source read and reasoned about. Planning, contracts, scaffolds.
- **Tier 2 — Build / syntax.** Code parses; modules import.
- **Tier 3 — `terraform validate` floor.** All Terraform modules pass `terraform validate`. Output committed under `plans/canonical/validate.txt`.
- **Tier 4 — `terraform plan` + `tfsec` + `checkov` dry-run.** All three pass against a placeholder profile / local backend, with output committed under `plans/canonical/`. **No live AWS deployment.**
- **Tier 5 — Live runtime.** Observed against deployed system. **Anti-claim for this repo at every version.**
- **Tier 6 — Customer-visible proof.** Real user saw it work in production. **Anti-claim for this repo at every version.**

## Current release

**v1 — Tier 4 — `terraform plan` + `tfsec` + `checkov` dry-run.** Real captured outputs ship under `plans/canonical/`:

- [`plans/canonical/validate.txt`](../plans/canonical/validate.txt) — `terraform validate` PASS
- [`plans/canonical/plan.txt`](../plans/canonical/plan.txt) — `terraform plan` for 50 resources against the placeholder profile
- [`plans/canonical/tfsec.txt`](../plans/canonical/tfsec.txt) — 37 passed, 1 documented ignore, 0 critical / 0 high / 0 medium / 0 low
- [`plans/canonical/checkov.txt`](../plans/canonical/checkov.txt) — 128 passed, 0 failed, 11 documented skips
- [`plans/canonical/manifest.json`](../plans/canonical/manifest.json) — captured-at date, Terraform + provider versions, scanner versions, plan hash, modules validated, placeholder profile, backend, composition deviation block, scanner suppression rationale, cost-table public-safety attestation

What this release does NOT include:

- No real `terraform apply` evidence (Tier 5).
- No real AWS-bill cost data (Tier 6 / customer-visible).
- No live cloud deployment evidence at any version of this repo.
- No retrieval-evaluation results (sibling repo's lane — see `production-rag-eval-harness`).
- No agent-runtime implementation proof (sibling repo's lane — see `agent-runtime-observability`).

## Reproduction guarantee

A reviewer with no prior context, on a 16 GB laptop with no AWS credentials configured, can clone this repo, install Terraform 1.9.x + tfsec 1.28.x + checkov 3.2.x, and run `make canonical` in <10 minutes wall-clock. Two reviewers running the same command against the same git SHA produce a byte-identical `manifest.json` (the `terraform plan` text output may differ on string formatting between Terraform patch versions; the resource count + plan hash should match).

## Anti-claims (forbidden in this repo's surface at every version)

- "Live-deployed Bedrock infrastructure"
- "Production-running Terraform module set"
- "Real AWS-bill cost evidence"
- "Customer-validated reference architecture"
- "Battle-tested in regulated environments"
