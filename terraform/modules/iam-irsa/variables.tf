variable "name_prefix" {
  type = string
}

variable "oidc_provider_arn" {
  type = string
}

variable "oidc_issuer_url" {
  type = string
}

variable "namespace" {
  type    = string
  default = "yggdrasil"
}

variable "service_account_name" {
  type    = string
  default = "yggdrasil"
}

variable "secret_arn" {
  type = string
}

variable "secret_kms_key_arn" {
  type = string
}

variable "backup_bucket_arn" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
