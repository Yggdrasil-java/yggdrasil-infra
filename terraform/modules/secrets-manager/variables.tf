variable "secret_name" {
  type = string
}

variable "documentdb_uri" {
  type      = string
  sensitive = true
}

variable "redis_uri" {
  type      = string
  sensitive = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
