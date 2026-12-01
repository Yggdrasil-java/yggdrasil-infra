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
  description = "EKS cluster security group permitted to reach DocumentDB on port 27017"
  type        = string
}

variable "instance_count" {
  type    = number
  default = 2
}

variable "instance_class" {
  type    = string
  default = "db.t3.medium"
}

variable "master_username" {
  type    = string
  default = "yggdrasil_admin"
}

variable "backup_retention_period" {
  type    = number
  default = 14
}

variable "tags" {
  type    = map(string)
  default = {}
}
