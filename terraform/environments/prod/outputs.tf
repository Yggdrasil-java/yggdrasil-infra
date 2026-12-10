output "eks_cluster_name" {
  value = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "backend_irsa_role_arn" {
  value = module.iam_irsa.backend_irsa_role_arn
}

output "runtime_secret_arn" {
  value = module.secrets_manager.secret_arn
}

output "backup_bucket_name" {
  value = module.s3_backups.bucket_name
}
