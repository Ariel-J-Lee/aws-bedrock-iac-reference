variable "name_prefix" {
  type        = string
  description = "Common prefix applied to resource names."
}

variable "aws_region" {
  type        = string
  description = "AWS region; used to build VPC-endpoint service names."
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the private VPC."
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "Private subnet CIDRs."
}

variable "availability_zone_names" {
  type        = list(string)
  description = "AZ names. Length must match private_subnet_cidrs."
}

variable "tags" {
  type        = map(string)
  description = "Cost-allocation tag set."
}

variable "kms_key_arn" {
  type        = string
  description = "CMK ARN used to encrypt the VPC flow logs group at rest."
}
