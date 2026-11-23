variable "cluster_name" {
  type = string
}

variable "kubernetes_version" {
  type    = string
  default = "1.31"
}

variable "vpc_id" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "capacity_type" {
  description = "ON_DEMAND for prod, SPOT for dev"
  type        = string
  default     = "ON_DEMAND"
}

variable "instance_types" {
  type    = list(string)
  default = ["m6i.large"]
}

variable "min_size" {
  type    = number
  default = 2
}

variable "desired_size" {
  type    = number
  default = 3
}

variable "max_size" {
  type    = number
  default = 10
}

variable "endpoint_public_access" {
  type    = bool
  default = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
