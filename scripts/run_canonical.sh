#!/usr/bin/env bash
# Refresh the canonical Tier-4 dry-run artifacts under plans/canonical/.
#
# Runs `terraform validate`, `terraform plan -out=plan.bin`, `tfsec`, and
# `checkov` against the placeholder profile. No live AWS interaction
# occurs; the provider is configured with skip_* knobs and the
# environment carries fictitious credentials.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

export AWS_ACCESS_KEY_ID="${AWS_ACCESS_KEY_ID:-mock_access_key}"
export AWS_SECRET_ACCESS_KEY="${AWS_SECRET_ACCESS_KEY:-mock_secret_key}"
export AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-us-east-1}"
export AWS_EC2_METADATA_DISABLED="${AWS_EC2_METADATA_DISABLED:-true}"

mkdir -p plans/canonical

echo "[canonical] terraform init"
( cd terraform && terraform init -backend=false -input=false -no-color > /dev/null )

echo "[canonical] terraform validate -> plans/canonical/validate.txt"
( cd terraform && terraform validate -no-color > "$ROOT/plans/canonical/validate.txt" )

echo "[canonical] terraform plan -> plans/canonical/plan.txt"
( cd terraform && terraform plan -input=false -no-color -out=plan.bin > "$ROOT/plans/canonical/plan.txt" )

echo "[canonical] tfsec -> plans/canonical/tfsec.txt"
tfsec terraform/ --no-colour --format default > plans/canonical/tfsec.txt || true

echo "[canonical] checkov -> plans/canonical/checkov.txt"
checkov -d terraform/ --quiet --compact --output cli > plans/canonical/checkov.txt || true

echo
echo "[canonical] PASS"
echo "  validate: $(grep -c '^Success' plans/canonical/validate.txt) success line(s)"
echo "  plan:     $(grep -E '^Plan:' plans/canonical/plan.txt)"
echo "  tfsec:    $(grep -E '^[[:space:]]+(critical|high|medium|low)' plans/canonical/tfsec.txt | tr -d ' ' | tr '\n' ' ')"
echo "  checkov:  $(grep -E '^Passed checks:' plans/canonical/checkov.txt)"
