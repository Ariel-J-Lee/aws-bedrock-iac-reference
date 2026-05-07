#!/usr/bin/env bash
# v1 smoke test: verify the documented file structure exists and the
# Tier-4 dry-run artifacts are present and non-empty.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

REQUIRED_FILES=(
  README.md
  LICENSE
  ROADMAP.md
  Makefile
  .gitignore

  terraform/main.tf
  terraform/variables.tf
  terraform/versions.tf
  terraform/outputs.tf
  terraform/network/main.tf
  terraform/network/variables.tf
  terraform/network/outputs.tf
  terraform/storage/main.tf
  terraform/storage/variables.tf
  terraform/storage/outputs.tf
  terraform/observability/main.tf
  terraform/observability/variables.tf
  terraform/observability/outputs.tf
  terraform/cost/main.tf
  terraform/cost/variables.tf
  terraform/cost/outputs.tf
  terraform/bedrock/iam.tf
  terraform/bedrock/guardrails.tf
  terraform/bedrock/lambda.tf
  terraform/bedrock/lambda_src/handler.py
  terraform/bedrock/variables.tf
  terraform/bedrock/outputs.tf
  terraform/graph/main.tf
  terraform/graph/variables.tf
  terraform/graph/outputs.tf

  plans/canonical/validate.txt
  plans/canonical/plan.txt
  plans/canonical/tfsec.txt
  plans/canonical/checkov.txt
  plans/canonical/manifest.json

  policies/README.md
  examples/README.md

  docs/architecture.md
  docs/bedrock-surface.md
  docs/cost-estimate.md
  docs/evidence-tier.md
  docs/graph-context.md
  docs/operations.md
  docs/security-posture.md

  scripts/plan.sh
  scripts/tfsec.sh
  scripts/checkov.sh
  scripts/run_canonical.sh
)

failed=0
for f in "${REQUIRED_FILES[@]}"; do
  if [[ ! -f "$f" ]]; then
    echo "MISSING: $f" >&2
    failed=1
  fi
done

# Every committed dry-run artifact under plans/canonical/ must be
# non-empty.
EVIDENCE_FILES=(
  plans/canonical/validate.txt
  plans/canonical/plan.txt
  plans/canonical/tfsec.txt
  plans/canonical/checkov.txt
  plans/canonical/manifest.json
)
for f in "${EVIDENCE_FILES[@]}"; do
  if [[ ! -s "$f" ]]; then
    echo "EMPTY: $f" >&2
    failed=1
  fi
done

# Every former v0 placeholder marker must be gone from the live
# Terraform tree.
if grep -RqE '^# v0 PLACEHOLDER' terraform/ 2>/dev/null; then
  echo "STALE: v0 PLACEHOLDER markers remain in terraform/" >&2
  failed=1
fi

if [[ $failed -ne 0 ]]; then
  echo "smoke FAILED" >&2
  exit 1
fi

echo "v1 smoke check OK: file structure intact, dry-run artifacts present, no stale v0 placeholders"
