variable "name_prefix" {
  type        = string
  description = "Common prefix applied to resource names."
}

variable "aws_region" {
  type        = string
  description = "AWS region; used in KMS key policy condition keys."
}

variable "account_id" {
  type        = string
  description = "Placeholder AWS account ID; used in KMS key policy ARNs at plan time."
}

variable "tags" {
  type        = map(string)
  description = "Cost-allocation tag set."
}
