output "vpc_id" {
  value = module.network.vpc_id
}

output "private_subnet_ids" {
  value = module.network.private_subnet_ids
}

output "kms_key_arn" {
  value = module.storage.kms_key_arn
}

output "bucket_id" {
  value = module.storage.bucket_id
}

output "lambda_function_arn" {
  value = module.bedrock.lambda_function_arn
}

output "lambda_role_arn" {
  value = module.bedrock.lambda_role_arn
}

output "guardrail_arn" {
  value = module.bedrock.guardrail_arn
}

output "neptune_cluster_endpoint" {
  value = module.graph.cluster_endpoint
}

output "lambda_log_group_name" {
  value = module.observability.lambda_log_group_name
}

output "monthly_budget_name" {
  value = module.cost.budget_name
}
