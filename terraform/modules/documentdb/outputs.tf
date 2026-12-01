output "endpoint" {
  value = aws_docdb_cluster.this.endpoint
}

output "connection_uri" {
  sensitive = true
  value     = "mongodb://${var.master_username}:${urlencode(random_password.master.result)}@${aws_docdb_cluster.this.endpoint}:27017/yggdrasil?tls=true&replicaSet=rs0&readPreference=secondaryPreferred&retryWrites=false"
}
