variable "aws_region" {
  description = "Primary AWS region (LGPD Brazil data residency)"
  type        = string
  default     = "sa-east-1"
}

variable "backup_bucket_name" {
  description = "Globally unique S3 bucket name for encrypted Yggdrasil backups"
  type        = string
  default     = "yggdrasil-staging-backups-sa-east-1"
}
