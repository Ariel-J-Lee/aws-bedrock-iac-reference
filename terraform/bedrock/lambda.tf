# Minimal Lambda harness: the canonical entry point that exercises
# Bedrock invocation through Guardrails. Per docs/bedrock-surface.md
# "Optional v1 add" — committed at v1 so `terraform plan` resolves
# the IAM-condition surface that ties Bedrock invocation to the
# Lambda execution role.
#
# The deployment package is sourced from a tiny zip archive committed
# under terraform/bedrock/lambda_src/ that contains a placeholder
# ``handler.py``. The zip is built deterministically by
# ``data "archive_file"``.

data "archive_file" "lambda_handler" {
  type        = "zip"
  source_dir  = "${path.module}/lambda_src"
  output_path = "${path.module}/lambda_handler.zip"
}

resource "aws_lambda_function" "bedrock_invoker" {
  #checkov:skip=CKV_AWS_272: Lambda code-signing adds significant operational surface (signing profile, key management) deferred to a future packet; documented in ROADMAP.md v2 deferral list.
  #checkov:skip=CKV_AWS_116: DLQ adds an SQS queue + IAM grants that are out of scope for the v1 reference; the Lambda is dry-run-only and never invoked at v1.
  function_name = "${var.name_prefix}-bedrock-invoker"
  description   = "Reference v1 Lambda: invokes Bedrock via Guardrails."
  role          = aws_iam_role.lambda_execution.arn

  runtime          = "python3.12"
  handler          = "handler.invoke"
  filename         = data.archive_file.lambda_handler.output_path
  source_code_hash = data.archive_file.lambda_handler.output_base64sha256

  timeout       = 30
  memory_size   = 512
  architectures = ["arm64"]

  reserved_concurrent_executions = var.lambda_reserved_concurrency

  # Encrypt environment variables at rest with the same CMK that
  # encrypts S3 + log groups; the Lambda role has Decrypt grants.
  kms_key_arn = var.kms_key_arn

  environment {
    variables = {
      BEDROCK_MODEL_ID    = var.bedrock_model_id
      BEDROCK_GUARDRAIL   = aws_bedrock_guardrail.this.guardrail_id
      BEDROCK_GUARDRAIL_V = aws_bedrock_guardrail_version.this.version
      BEDROCK_REGION      = var.aws_region
      LOG_LEVEL           = "INFO"
    }
  }

  vpc_config {
    subnet_ids         = var.private_subnet_ids
    security_group_ids = [var.lambda_security_group_id]
  }

  tracing_config {
    mode = "Active"
  }

  logging_config {
    log_format            = "JSON"
    log_group             = var.lambda_log_group_name
    application_log_level = "INFO"
    system_log_level      = "WARN"
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-bedrock-invoker"
  })

  depends_on = [
    aws_iam_role_policy.lambda_inline,
  ]
}
