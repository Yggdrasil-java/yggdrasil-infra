resource "random_password" "jwt_secret" {
  length  = 64
  special = false
}

resource "aws_kms_key" "this" {
  description             = "KMS key encrypting runtime secrets for ${var.secret_name}"
  deletion_window_in_days = 14
  enable_key_rotation     = true
  tags                    = var.tags
}

resource "aws_secretsmanager_secret" "runtime" {
  name                    = var.secret_name
  description             = "Yggdrasil runtime credentials consumed via External Secrets Operator"
  kms_key_id              = aws_kms_key.this.arn
  recovery_window_in_days = 14
  tags                    = var.tags
}

resource "aws_secretsmanager_secret_version" "runtime" {
  secret_id = aws_secretsmanager_secret.runtime.id
  secret_string = jsonencode({
    jwt_secret     = random_password.jwt_secret.result
    documentdb_uri = var.documentdb_uri
    redis_uri      = var.redis_uri
  })
}
