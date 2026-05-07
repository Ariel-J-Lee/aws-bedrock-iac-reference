variable "name_prefix" {
  type        = string
  description = "Common prefix applied to resource names."
}

variable "vpc_id" {
  type        = string
  description = "VPC ID the Neptune cluster's security group attaches to."
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "Private subnet IDs the Neptune subnet group spans."
}

variable "lambda_security_group_id" {
  type        = string
  description = "Lambda SG that gets HTTPS ingress to Neptune (port 8182)."
}

variable "kms_key_arn" {
  type        = string
  description = "CMK ARN used to encrypt the Neptune storage layer."
}

variable "tags" {
  type        = map(string)
  description = "Cost-allocation tag set."
}
