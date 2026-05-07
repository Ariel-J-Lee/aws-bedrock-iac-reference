output "lambda_log_group_name" {
  value = aws_cloudwatch_log_group.lambda.name
}

output "bedrock_log_group_name" {
  value = aws_cloudwatch_log_group.bedrock.name
}

output "xray_sampling_rule_arn" {
  value = aws_xray_sampling_rule.lambda_bedrock.arn
}
