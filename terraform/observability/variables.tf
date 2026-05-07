variable "name_prefix" {
  type        = string
  description = "Common prefix applied to resource names."
}

variable "log_retention_days" {
  type        = number
  description = "CloudWatch log retention in days."
}

variable "kms_key_arn" {
  type        = string
  description = "CMK ARN used to encrypt log groups at rest."
}

variable "tags" {
  type        = map(string)
  description = "Cost-allocation tag set."
}
