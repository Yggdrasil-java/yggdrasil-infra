provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "yggdrasil"
      Environment = "dev"
      ManagedBy   = "terraform"
    }
  }
}
