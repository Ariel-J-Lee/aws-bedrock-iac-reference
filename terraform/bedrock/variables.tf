variable "name_prefix" {
  type        = string
  description = "Common prefix applied to resource names."
}

variable "aws_region" {
  type        = string
  description = "AWS region; used in the foundation-model ARN."
}

variable "account_id" {
  type        = string
  description = "Placeholder AWS account ID used in IAM policy ARNs."
}

variable "bedrock_model_id" {
  type        = string
  description = "Bedrock model identifier the IAM role grants access to."
}

variable "lambda_reserved_concurrency" {
  type        = number
  description = "Reserved concurrency cap for the Bedrock-invoking Lambda."
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "Private subnet IDs the Lambda runs in."
}

variable "lambda_security_group_id" {
  type        = string
  description = "Security group ID for the Lambda's network interfaces."
}

variable "lambda_log_group_name" {
  type        = string
  description = "CloudWatch log group name for the Lambda."
}

variable "bedrock_log_group_name" {
  type        = string
  description = "CloudWatch log group name for Bedrock invocation logs."
}

variable "kms_key_arn" {
  type        = string
  description = "CMK ARN the Lambda is granted Decrypt/GenerateDataKey on."
}

variable "bucket_arn" {
  type        = string
  description = "S3 bucket ARN the Lambda is granted GetObject/PutObject on."
}

variable "tags" {
  type        = map(string)
  description = "Cost-allocation tag set."
}
