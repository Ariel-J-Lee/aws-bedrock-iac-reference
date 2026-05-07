resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${var.name_prefix}-bedrock-invoker"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_arn

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-lambda-logs"
  })
}

resource "aws_cloudwatch_log_group" "bedrock" {
  name              = "/aws/bedrock/${var.name_prefix}-invocations"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_arn

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-bedrock-logs"
  })
}

# X-Ray sampling rule: 1% of requests reservoir-sampled, then 5%
# fixed-rate. Rule applies only to the Lambda + Bedrock service
# names emitted by this reference workload.
resource "aws_xray_sampling_rule" "lambda_bedrock" {
  rule_name      = "${var.name_prefix}-lambda-bedrock"
  priority       = 1000
  reservoir_size = 1
  fixed_rate     = 0.05
  host           = "*"
  http_method    = "*"
  service_name   = "${var.name_prefix}-*"
  service_type   = "*"
  url_path       = "*"
  resource_arn   = "*"
  version        = 1
}
