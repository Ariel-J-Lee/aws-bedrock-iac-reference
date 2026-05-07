provider "aws" {
  region = var.aws_region

  # `terraform plan` runs against this provider configuration without
  # live AWS credentials; the `skip_*` knobs short-circuit the
  # AWS-side calls that would otherwise require them. Documented in
  # docs/operations.md and in plans/canonical/manifest.json.
  skip_credentials_validation = true
  skip_region_validation      = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  default_tags {
    tags = var.cost_allocation_tags
  }
}

provider "random" {}
provider "archive" {}

locals {
  # Deterministic placeholder account-id used in IAM policy ARNs at
  # plan time. Reviewers see a clearly-fictitious 12-digit value
  # instead of any real account-id.
  account_id = "012345678901"
}

module "network" {
  source = "./network"

  name_prefix             = var.name_prefix
  aws_region              = var.aws_region
  vpc_cidr                = var.vpc_cidr
  private_subnet_cidrs    = var.private_subnet_cidrs
  availability_zone_names = var.availability_zone_names
  tags                    = var.cost_allocation_tags
  kms_key_arn             = module.storage.kms_key_arn
}

module "storage" {
  source = "./storage"

  name_prefix = var.name_prefix
  aws_region  = var.aws_region
  account_id  = local.account_id
  tags        = var.cost_allocation_tags
}

module "observability" {
  source = "./observability"

  name_prefix        = var.name_prefix
  log_retention_days = var.log_retention_days
  kms_key_arn        = module.storage.kms_key_arn
  tags               = var.cost_allocation_tags
}

module "cost" {
  source = "./cost"

  name_prefix        = var.name_prefix
  monthly_budget_usd = var.monthly_budget_usd
  tags               = var.cost_allocation_tags
}

module "bedrock" {
  source = "./bedrock"

  name_prefix                 = var.name_prefix
  aws_region                  = var.aws_region
  account_id                  = local.account_id
  bedrock_model_id            = var.bedrock_model_id
  lambda_reserved_concurrency = var.lambda_reserved_concurrency
  private_subnet_ids          = module.network.private_subnet_ids
  lambda_security_group_id    = module.network.lambda_security_group_id
  lambda_log_group_name       = module.observability.lambda_log_group_name
  bedrock_log_group_name      = module.observability.bedrock_log_group_name
  kms_key_arn                 = module.storage.kms_key_arn
  bucket_arn                  = module.storage.bucket_arn
  tags                        = var.cost_allocation_tags
}

module "graph" {
  source = "./graph"

  name_prefix              = var.name_prefix
  vpc_id                   = module.network.vpc_id
  private_subnet_ids       = module.network.private_subnet_ids
  lambda_security_group_id = module.network.lambda_security_group_id
  kms_key_arn              = module.storage.kms_key_arn
  tags                     = var.cost_allocation_tags
}
