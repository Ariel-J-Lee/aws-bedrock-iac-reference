# v0 PLACEHOLDER. Real Terraform implementation arrives at v1 (Tier 4
# dry-run preferred / Tier 3 floor) in a future implementation packet.
# This file is intentionally inert at v0.
#
# v1 contract: declare the IAM role scoped for `bedrock:InvokeModel`
# (and/or the Converse API) over a stated model family, with a Lambda
# execution role and explicit allow/deny lists. No `Resource: "*"`
# wildcards. Permission boundaries on principal roles.
