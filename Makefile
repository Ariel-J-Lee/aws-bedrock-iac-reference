.PHONY: help smoke validate plan tfsec checkov canonical

# Mock AWS credentials for the dry-run target. The provider is
# configured with skip_credentials_validation + skip_metadata_api_check
# + skip_requesting_account_id so no live AWS-side call occurs.
export AWS_ACCESS_KEY_ID ?= mock_access_key
export AWS_SECRET_ACCESS_KEY ?= mock_secret_key
export AWS_DEFAULT_REGION ?= us-east-1
export AWS_EC2_METADATA_DISABLED ?= true

help:
	@echo "aws-bedrock-iac-reference"
	@echo ""
	@echo "Targets:"
	@echo "  smoke       verify the file-structure contract"
	@echo "  validate    terraform init + terraform validate (Tier 3 floor)"
	@echo "  plan        terraform plan against the placeholder profile (Tier 4)"
	@echo "  tfsec       tfsec scan over the IaC tree"
	@echo "  checkov     checkov scan over the IaC tree"
	@echo "  canonical   validate + plan + tfsec + checkov; refresh plans/canonical/"

smoke:
	@bash tests/smoke.sh

validate:
	@cd terraform && terraform init -backend=false -input=false -no-color > /dev/null && terraform validate -no-color

plan:
	@cd terraform && terraform init -backend=false -input=false -no-color > /dev/null && terraform plan -input=false -no-color -out=plan.bin > /tmp/aro-iac-plan.txt 2>&1 && tail -3 /tmp/aro-iac-plan.txt

tfsec:
	@tfsec terraform/ --no-colour --format default

checkov:
	@checkov -d terraform/ --quiet --compact --output cli

canonical:
	@bash scripts/run_canonical.sh
