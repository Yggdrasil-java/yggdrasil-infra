output "secret_arn" {
  value = aws_secretsmanager_secret.runtime.arn
}

output "kms_key_arn" {
  value = aws_kms_key.this.arn
}
