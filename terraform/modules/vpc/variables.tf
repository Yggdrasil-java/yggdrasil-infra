variable "name_prefix" {
  description = "Resource naming prefix (e.g. yggdrasil-prod)"
  type        = string
}

variable "vpc_cidr" {
  description = "Primary CIDR block for the VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "availability_zones" {
  description = "Three availability zones in sa-east-1"
  type        = list(string)
  default     = ["sa-east-1a", "sa-east-1b", "sa-east-1c"]
}

variable "cluster_name" {
  description = "EKS cluster name for subnet discovery tags"
  type        = string
}

variable "single_nat_gateway" {
  description = "Use a single NAT Gateway (true in dev to reduce cost; false in prod for Multi-AZ HA)"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}
