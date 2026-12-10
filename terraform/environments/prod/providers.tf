provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "yggdrasil"
      Environment = "prod"
      ManagedBy   = "terraform"
    }
  }
}
