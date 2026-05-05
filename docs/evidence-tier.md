# Evidence tier

This repository explicitly states the evidence tier of every release. The honesty discipline is load-bearing: a release at Tier 1 must not claim Tier 4 evidence; a release at Tier 4 dry-run must not claim Tier 5 evidence; Tier 5 (live deployment) and Tier 6 (customer-visible proof) are anti-claims at every version of this repo.

## Tier definitions (used here)

- **Tier 1 — Static Trace.** Source read and reasoned about. Planning, contracts, scaffolds.
- **Tier 2 — Build / syntax.** Code parses; modules import.
- **Tier 3 — `terraform validate` floor.** All Terraform modules pass `terraform validate`. Output committed under `plans/canonical/validate.txt`.
- **Tier 4 — `terraform plan` + `tfsec` + `checkov` dry-run preferred.** All three pass against a placeholder profile / local backend, with output committed under `plans/canonical/`. **No live AWS deployment.**
- **Tier 5 — Live runtime.** Observed against deployed system. **Anti-claim for this repo at every version.**
- **Tier 6 — Customer-visible proof.** Real user saw it work in production. **Anti-claim for this repo at every version.**

## Current release

**v0 — Tier 1 — Static Trace.** Controlled scaffold only.

- No real `terraform plan` output.
- No real `tfsec` output.
- No real `checkov` output.
- No real cost numbers.
- No real cloud-deployment evidence.
- No retrieval-evaluation results (sibling repo's lane).
- No runtime implementation proof (sibling repo's lane).

## Target for next release

**v1 — Tier 4 dry-run preferred / Tier 3 floor acceptable.** Targets:

- **Tier 4 dry-run** (recommended): `make plan` runs `terraform init && terraform validate && terraform plan` against a placeholder profile; `make tfsec` and `make checkov` run and pass; outputs committed under `plans/canonical/` with a manifest carrying captured-at date, Terraform version, AWS provider version, modules validated, plan hash, scanner versions, placeholder profile, backend, composition deviation block, and cost-table public-safety attestation.
- **Tier 3 floor** (acceptable): `make validate` runs `terraform validate` across all modules and passes; output committed under `plans/canonical/validate.txt` with a Tier-3 manifest. The README explicitly states "Tier 3 dry-run reference" — does not claim Tier 4 evidence.
- A reviewer with no prior context, on a 16 GB laptop with no AWS credentials configured, can clone, install Terraform + tfsec + checkov, and run the chosen target in <10 minutes wall-clock.

## Anti-claims (forbidden in this repo's surface at every version)

- "Live-deployed Bedrock infrastructure"
- "Production-running Terraform module set"
- "Real AWS-bill cost evidence"
- "Customer-validated reference architecture"
- "Battle-tested in regulated environments"
- "Continuous deployment to AWS via this IaC"
- "Tier 5 evidence" / "Tier 6 evidence"

These over-claim what a dry-run reference architecture can demonstrate.
