output "cluster_endpoint" {
  value = aws_neptune_cluster.this.endpoint
}

output "cluster_reader_endpoint" {
  value = aws_neptune_cluster.this.reader_endpoint
}

output "cluster_id" {
  value = aws_neptune_cluster.this.id
}

output "neptune_security_group_id" {
  value = aws_security_group.neptune.id
}
