variable "name_prefix" {
  description = "Common prefix applied to every resource name. Keeps the dry-run plan deterministic."
  type        = string
  default     = "aro-bedrock-ref"
}

variable "aws_region" {
  description = "AWS region. Bedrock model availability varies; us-east-1 is the documented default."
  type        = string
  default     = "us-east-1"
}

variable "bedrock_model_id" {
  description = "Bedrock model identifier the invocation IAM role grants access to."
  type        = string
  default     = "anthropic.claude-3-5-sonnet-20241022-v2:0"
}

variable "lambda_reserved_concurrency" {
  description = "Reserved concurrency cap for the Bedrock-invoking Lambda. Bounded cost-control surface."
  type        = number
  default     = 5

  validation {
    condition     = var.lambda_reserved_concurrency >= 1 && var.lambda_reserved_concurrency <= 100
    error_message = "Reserved concurrency must be between 1 and 100 for the v1 reference shape."
  }
}

variable "log_retention_days" {
  description = "CloudWatch log retention. >=365 satisfies the long-retention guideline; documented in docs/operations.md."
  type        = number
  default     = 365
}

variable "monthly_budget_usd" {
  description = "AWS Budgets monthly threshold (USD) for the v1 reference workload."
  type        = number
  default     = 50
}

variable "cost_allocation_tags" {
  description = "Cost-allocation tag set applied across all taggable resources."
  type        = map(string)
  default = {
    Project     = "aws-bedrock-iac-reference"
    Environment = "reference"
    Owner       = "portfolio"
    Lifecycle   = "dry-run-only"
  }
}

variable "vpc_cidr" {
  description = "CIDR block for the private VPC. /20 leaves room for two private subnets."
  type        = string
  default     = "10.42.0.0/20"
}

variable "private_subnet_cidrs" {
  description = "Two private subnet CIDRs. No public subnets are provisioned at v1."
  type        = list(string)
  default     = ["10.42.0.0/24", "10.42.1.0/24"]
}

variable "availability_zone_names" {
  description = "Two AZs. Single-region/multi-AZ is the v1 default; multi-AZ HA is v2."
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}
