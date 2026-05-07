variable "name_prefix" {
  type        = string
  description = "Common prefix applied to resource names."
}

variable "monthly_budget_usd" {
  type        = number
  description = "Monthly budget threshold in USD."
}

variable "tags" {
  type        = map(string)
  description = "Cost-allocation tag set."
}
