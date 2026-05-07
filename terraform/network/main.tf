resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-vpc"
  })
}

# VPC Flow Logs to CloudWatch. Captures REJECT events plus accepted
# traffic across the private subnets so a reviewer can audit east-west
# flows (Lambda → VPC endpoint → AWS service).
resource "aws_cloudwatch_log_group" "vpc_flow" {
  name              = "/aws/vpc/${var.name_prefix}-flow"
  retention_in_days = 365
  kms_key_id        = var.kms_key_arn

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-vpc-flow-logs"
  })
}

# Default VPC security group: explicitly empty (no ingress, no egress)
# so the AWS default-allow rules do not apply. Documented in
# docs/security-posture.md.
resource "aws_default_security_group" "this" {
  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-default-sg-locked"
  })
}

resource "aws_iam_role" "vpc_flow" {
  name = "${var.name_prefix}-vpc-flow"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "vpc-flow-logs.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = var.tags
}

resource "aws_iam_role_policy" "vpc_flow" {
  name = "${var.name_prefix}-vpc-flow-write"
  role = aws_iam_role.vpc_flow.id

  # The wildcard at the end of the ARN matches log streams INSIDE the
  # named log group (`${log_group_arn}:*`), not arbitrary log groups.
  # This is the AWS-documented IAM pattern for VPC-flow-log delivery
  # roles; the role principal is constrained to
  # `vpc-flow-logs.amazonaws.com` via the trust policy above.
  policy = jsonencode({
    #tfsec:ignore:aws-iam-no-policy-wildcards
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "logs:CreateLogStream",
        "logs:PutLogEvents",
        "logs:DescribeLogGroups",
        "logs:DescribeLogStreams",
      ]
      Resource = "${aws_cloudwatch_log_group.vpc_flow.arn}:*"
    }]
  })
}

resource "aws_flow_log" "this" {
  vpc_id                   = aws_vpc.this.id
  iam_role_arn             = aws_iam_role.vpc_flow.arn
  log_destination          = aws_cloudwatch_log_group.vpc_flow.arn
  log_destination_type     = "cloud-watch-logs"
  traffic_type             = "ALL"
  max_aggregation_interval = 60

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-vpc-flow"
  })
}

resource "aws_subnet" "private" {
  count             = length(var.private_subnet_cidrs)
  vpc_id            = aws_vpc.this.id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = var.availability_zone_names[count.index]

  # No `map_public_ip_on_launch`; private subnet only. No NAT gateway
  # at v1; AWS-service egress flows through the VPC endpoints.

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-private-${count.index}"
    Tier = "private"
  })
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-private-rt"
  })
}

resource "aws_route_table_association" "private" {
  count          = length(aws_subnet.private)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

# Lambda execution security group: default-deny posture, HTTPS-only
# egress to the VPC CIDR (the VPC endpoints terminate inside).
resource "aws_security_group" "lambda" {
  #checkov:skip=CKV2_AWS_5: this SG is attached via the bedrock module's aws_lambda_function.vpc_config block; checkov can't follow the cross-module reference.
  name        = "${var.name_prefix}-lambda-sg"
  description = "Lambda execution SG. HTTPS egress to VPC endpoints only."
  vpc_id      = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-lambda-sg"
  })
}

resource "aws_vpc_security_group_egress_rule" "lambda_https_to_vpc" {
  security_group_id = aws_security_group.lambda.id
  description       = "HTTPS to VPC endpoints"
  cidr_ipv4         = var.vpc_cidr
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

# VPC-endpoint security group: HTTPS ingress from Lambda SG only.
resource "aws_security_group" "vpce" {
  name        = "${var.name_prefix}-vpce-sg"
  description = "VPC endpoint SG. HTTPS ingress from Lambda SG only."
  vpc_id      = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-vpce-sg"
  })
}

resource "aws_vpc_security_group_ingress_rule" "vpce_https_from_lambda" {
  security_group_id            = aws_security_group.vpce.id
  description                  = "HTTPS from Lambda SG"
  referenced_security_group_id = aws_security_group.lambda.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
}

# Interface VPC endpoints for Bedrock runtime, KMS, and CloudWatch
# Logs. Gateway endpoint for S3 (cheaper than the interface form).
resource "aws_vpc_endpoint" "bedrock_runtime" {
  vpc_id              = aws_vpc.this.id
  service_name        = "com.amazonaws.${var.aws_region}.bedrock-runtime"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = aws_subnet.private[*].id
  security_group_ids  = [aws_security_group.vpce.id]
  private_dns_enabled = true

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-vpce-bedrock-runtime"
  })
}

resource "aws_vpc_endpoint" "kms" {
  vpc_id              = aws_vpc.this.id
  service_name        = "com.amazonaws.${var.aws_region}.kms"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = aws_subnet.private[*].id
  security_group_ids  = [aws_security_group.vpce.id]
  private_dns_enabled = true

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-vpce-kms"
  })
}

resource "aws_vpc_endpoint" "logs" {
  vpc_id              = aws_vpc.this.id
  service_name        = "com.amazonaws.${var.aws_region}.logs"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = aws_subnet.private[*].id
  security_group_ids  = [aws_security_group.vpce.id]
  private_dns_enabled = true

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-vpce-logs"
  })
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private.id]

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-vpce-s3"
  })
}
