.PHONY: help smoke validate plan tfsec checkov

help:
	@echo "aws-bedrock-iac-reference — v0 controlled scaffold"
	@echo ""
	@echo "Targets:"
	@echo "  smoke    verify v0 file structure (real test, passes when shell is intact)"
	@echo "  validate placeholder; lands at Tier 3 (validate floor) in a future implementation packet"
	@echo "  plan     placeholder; lands at Tier 4 dry-run in a future implementation packet"
	@echo "  tfsec    placeholder; lands at Tier 4 dry-run in a future implementation packet"
	@echo "  checkov  placeholder; lands at Tier 4 dry-run in a future implementation packet"

smoke:
	@bash tests/smoke.sh

validate:
	@echo "v0 scaffold; arrives at Tier-3 (validate floor) in a future implementation packet."
	@exit 1

plan:
	@echo "v0 scaffold; arrives at Tier-4 dry-run in a future implementation packet."
	@exit 1

tfsec:
	@echo "v0 scaffold; arrives at Tier-4 dry-run in a future implementation packet."
	@exit 1

checkov:
	@echo "v0 scaffold; arrives at Tier-4 dry-run in a future implementation packet."
	@exit 1
