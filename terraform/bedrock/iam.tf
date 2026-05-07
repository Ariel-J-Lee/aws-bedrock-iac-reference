# Lambda execution role: assumes from Lambda service only.
resource "aws_iam_role" "lambda_execution" {
  name = "${var.name_prefix}-lambda-exec"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      },
    ]
  })

  permissions_boundary = aws_iam_policy.lambda_boundary.arn

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-lambda-exec"
  })
}

# Permission boundary: caps the Lambda role's effective permissions
# regardless of any future inline-policy attachments. Documents the
# upper bound so a reviewer can verify least-privilege without
# walking every attached policy.
resource "aws_iam_policy" "lambda_boundary" {
  #checkov:skip=CKV_AWS_290: ec2 network-interface and xray put-* APIs do not support resource-level permissions; AWS-documented v1 IAM pattern.
  #checkov:skip=CKV_AWS_355: wildcard resource required by the AWS API surface for ec2:CreateNetworkInterface, ec2:DescribeNetworkInterfaces, xray:PutTraceSegments, xray:PutTelemetryRecords. Documented in docs/security-posture.md.
  name = "${var.name_prefix}-lambda-boundary"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "BedrockInvoke"
        Effect = "Allow"
        Action = [
          "bedrock:InvokeModel",
          "bedrock:InvokeModelWithResponseStream",
          "bedrock:Converse",
          "bedrock:ConverseStream",
          "bedrock:ApplyGuardrail",
        ]
        Resource = [
          "arn:aws:bedrock:${var.aws_region}::foundation-model/${var.bedrock_model_id}",
          aws_bedrock_guardrail.this.guardrail_arn,
        ]
      },
      {
        Sid    = "S3Object"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
        ]
        Resource = "${var.bucket_arn}/*"
      },
      {
        Sid    = "S3Bucket"
        Effect = "Allow"
        Action = [
          "s3:ListBucket",
        ]
        Resource = var.bucket_arn
      },
      {
        Sid    = "KmsUse"
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey",
          "kms:DescribeKey",
        ]
        Resource = var.kms_key_arn
      },
      {
        Sid    = "LogsWrite"
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
        ]
        Resource = [
          "arn:aws:logs:${var.aws_region}:${var.account_id}:log-group:${var.lambda_log_group_name}:*",
          "arn:aws:logs:${var.aws_region}:${var.account_id}:log-group:${var.bedrock_log_group_name}:*",
        ]
      },
      {
        Sid    = "VpcExecution"
        Effect = "Allow"
        Action = [
          "ec2:CreateNetworkInterface",
          "ec2:DescribeNetworkInterfaces",
          "ec2:DeleteNetworkInterface",
          "ec2:AssignPrivateIpAddresses",
          "ec2:UnassignPrivateIpAddresses",
        ]
        Resource = "*"
      },
      {
        Sid    = "XrayTrace"
        Effect = "Allow"
        Action = [
          "xray:PutTraceSegments",
          "xray:PutTelemetryRecords",
        ]
        Resource = "*"
      },
    ]
  })

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-lambda-boundary"
  })
}

# Lambda inline policy: identical to the boundary at v1 (permission
# boundary is the upper cap; inline policy is the actual grant). A
# future version may shrink the inline policy below the boundary.
resource "aws_iam_role_policy" "lambda_inline" {
  #checkov:skip=CKV_AWS_290: identical policy to the boundary above; same AWS-API constraints apply.
  #checkov:skip=CKV_AWS_355: see boundary policy above.
  name = "${var.name_prefix}-lambda-inline"
  role = aws_iam_role.lambda_execution.id

  policy = aws_iam_policy.lambda_boundary.policy
}
