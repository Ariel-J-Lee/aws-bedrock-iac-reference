output "lambda_function_name" {
  value = aws_lambda_function.bedrock_invoker.function_name
}

output "lambda_function_arn" {
  value = aws_lambda_function.bedrock_invoker.arn
}

output "lambda_role_arn" {
  value = aws_iam_role.lambda_execution.arn
}

output "guardrail_id" {
  value = aws_bedrock_guardrail.this.guardrail_id
}

output "guardrail_arn" {
  value = aws_bedrock_guardrail.this.guardrail_arn
}

output "guardrail_version" {
  value = aws_bedrock_guardrail_version.this.version
}
