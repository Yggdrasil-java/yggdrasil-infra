variable "name_prefix" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "isolated_subnet_ids" {
  type = list(string)
}

variable "allowed_security_group_id" {
  description = "EKS cluster security group permitted to reach Redis on port 6379"
  type        = string
}

variable "node_type" {
  type    = string
  default = "cache.t4g.medium"
}

variable "num_cache_clusters" {
  type    = number
  default = 2
}

variable "tags" {
  type    = map(string)
  default = {}
}
