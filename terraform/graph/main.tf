# Pattern A: Neptune Serverless graph backend.
#
# Composition: Bedrock + Neptune Serverless + S3 + RDS PostgreSQL
# (relational only). This module ships the Neptune Serverless cluster
# alone; the relational store lives in a sibling stack outside the
# v1 reference (documented as v2 follow-on in docs/graph-context.md).
#
# Composition deviation rule (PACKET-013 / 017): the v1 reference
# explicitly avoids Pinecone, OpenSearch, the Aurora Serverless v2 +
# DynamoDB combination, ECS/Fargate workload dispatch, and FastAPI
# API surface. The chosen Pattern-A composition is documented in
# plans/canonical/manifest.json#composition_deviation.

resource "aws_neptune_subnet_group" "this" {
  name       = "${var.name_prefix}-graph-subnets"
  subnet_ids = var.private_subnet_ids

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-graph-subnets"
  })
}

resource "aws_security_group" "neptune" {
  name        = "${var.name_prefix}-graph-neptune-sg"
  description = "Neptune Serverless SG. HTTPS ingress from Lambda SG only."
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-graph-neptune-sg"
  })
}

resource "aws_vpc_security_group_ingress_rule" "neptune_https_from_lambda" {
  security_group_id            = aws_security_group.neptune.id
  description                  = "HTTPS from Lambda SG"
  referenced_security_group_id = var.lambda_security_group_id
  from_port                    = 8182
  to_port                      = 8182
  ip_protocol                  = "tcp"
}

resource "aws_neptune_cluster" "this" {
  cluster_identifier                  = "${var.name_prefix}-graph"
  engine                              = "neptune"
  neptune_subnet_group_name           = aws_neptune_subnet_group.this.name
  vpc_security_group_ids              = [aws_security_group.neptune.id]
  storage_encrypted                   = true
  kms_key_arn                         = var.kms_key_arn
  iam_database_authentication_enabled = true
  apply_immediately                   = true
  skip_final_snapshot                 = true
  deletion_protection                 = true

  copy_tags_to_snapshot          = true
  backup_retention_period        = 7
  enable_cloudwatch_logs_exports = ["audit"]

  serverless_v2_scaling_configuration {
    min_capacity = 1.0
    max_capacity = 4.0
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-graph"
  })
}

resource "aws_neptune_cluster_instance" "this" {
  identifier         = "${var.name_prefix}-graph-instance"
  cluster_identifier = aws_neptune_cluster.this.id
  instance_class     = "db.serverless"
  engine             = "neptune"
  apply_immediately  = true

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-graph-instance"
  })
}
