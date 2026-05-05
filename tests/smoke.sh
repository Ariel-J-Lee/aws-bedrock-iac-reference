#!/usr/bin/env bash
# v0 scaffold smoke test: verify the documented file structure exists and
# every stub `.tf` file carries the v0 placeholder marker. Real test,
# minimal, passes when the shell is intact.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

REQUIRED_FILES=(
  README.md
  LICENSE
  ROADMAP.md
  Makefile
  .gitignore
  terraform/bedrock/invocation.tf
  terraform/bedrock/guardrails.tf
  terraform/network/vpc.tf
  terraform/network/endpoints.tf
  terraform/network/security_groups.tf
  terraform/storage/s3.tf
  terraform/storage/kms.tf
  terraform/observability/cloudwatch.tf
  terraform/observability/xray.tf
  terraform/cost/budgets.tf
  terraform/cost/tags.tf
  terraform/graph/README.md
  policies/README.md
  examples/README.md
  plans/README.md
  scripts/plan.sh
  scripts/tfsec.sh
  scripts/checkov.sh
  docs/architecture.md
  docs/bedrock-surface.md
  docs/graph-context.md
  docs/cost-estimate.md
  docs/security-posture.md
  docs/operations.md
  docs/evidence-tier.md
)

failed=0

for f in "${REQUIRED_FILES[@]}"; do
  if [[ ! -f "$f" ]]; then
    echo "MISSING: $f" >&2
    failed=1
  fi
done

STUB_TF_FILES=(
  terraform/bedrock/invocation.tf
  terraform/bedrock/guardrails.tf
  terraform/network/vpc.tf
  terraform/network/endpoints.tf
  terraform/network/security_groups.tf
  terraform/storage/s3.tf
  terraform/storage/kms.tf
  terraform/observability/cloudwatch.tf
  terraform/observability/xray.tf
  terraform/cost/budgets.tf
  terraform/cost/tags.tf
)

for f in "${STUB_TF_FILES[@]}"; do
  if [[ -f "$f" ]] && ! grep -q "v0 PLACEHOLDER" "$f"; then
    echo "MISSING v0 PLACEHOLDER marker in stub: $f" >&2
    failed=1
  fi
done

if [[ "$failed" == "1" ]]; then
  echo "v0 smoke check FAILED" >&2
  exit 1
fi

echo "v0 smoke check OK: file structure intact, placeholder markers present"
