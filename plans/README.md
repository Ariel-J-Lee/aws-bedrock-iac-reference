# Plans

> **v0 PLACEHOLDER.** This directory's real content arrives at v1 in a future implementation packet. The empty state is intentional and is not evidence.

The v1 release will populate this directory with:

- `plans/canonical/plan.txt` — `terraform plan` output (Tier 4 dry-run).
- `plans/canonical/validate.txt` — `terraform validate` output (Tier 3 floor; included even at Tier 4).
- `plans/canonical/tfsec.txt` — `tfsec` output (Tier 4).
- `plans/canonical/checkov.txt` — `checkov` output (Tier 4).
- `plans/canonical/manifest.json` — captured-at date, Terraform version, AWS provider version, modules validated, plan hash, tfsec/checkov versions, placeholder profile, backend, composition deviation block, cost-table public-safety attestation.

**No fake plan output, no fake scanner output, no fake manifest at v0. No real plan output at v0 either.** Real Tier-4 dry-run artifacts appear here only when the implementation packet runs the canonical dry-run end-to-end.
