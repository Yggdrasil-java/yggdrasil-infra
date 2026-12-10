locals {
  name_prefix  = "yggdrasil-dev"
  cluster_name = "yggdrasil-dev-eks"
  tags = {
    Project     = "yggdrasil"
    Environment = "dev"
  }
}

module "vpc" {
  source             = "../../modules/vpc"
  name_prefix        = local.name_prefix
  vpc_cidr           = "10.20.0.0/16"
  availability_zones = ["sa-east-1a", "sa-east-1b", "sa-east-1c"]
  cluster_name       = local.cluster_name
  single_nat_gateway = true
  tags               = local.tags
}

module "eks" {
  source             = "../../modules/eks"
  cluster_name       = local.cluster_name
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  capacity_type      = "SPOT"
  instance_types     = ["t3.large"]
  min_size           = 1
  desired_size       = 2
  max_size           = 4
  tags               = local.tags
}

module "documentdb" {
  source                    = "../../modules/documentdb"
  name_prefix               = local.name_prefix
  vpc_id                    = module.vpc.vpc_id
  isolated_subnet_ids       = module.vpc.isolated_subnet_ids
  allowed_security_group_id = module.eks.cluster_security_group_id
  instance_count            = 1
  instance_class            = "db.t3.medium"
  tags                      = local.tags
}

module "elasticache_redis" {
  source                    = "../../modules/elasticache-redis"
  name_prefix               = local.name_prefix
  vpc_id                    = module.vpc.vpc_id
  isolated_subnet_ids       = module.vpc.isolated_subnet_ids
  allowed_security_group_id = module.eks.cluster_security_group_id
  num_cache_clusters        = 1
  node_type                 = "cache.t4g.small"
  tags                      = local.tags
}

module "secrets_manager" {
  source         = "../../modules/secrets-manager"
  secret_name    = "yggdrasil/dev/runtime"
  documentdb_uri = module.documentdb.connection_uri
  redis_uri      = module.elasticache_redis.connection_uri
  tags           = local.tags
}

module "s3_backups" {
  source         = "../../modules/s3-backups"
  bucket_name    = var.backup_bucket_name
  retention_days = 30
  tags           = local.tags
}

module "iam_irsa" {
  source             = "../../modules/iam-irsa"
  name_prefix        = local.name_prefix
  oidc_provider_arn  = module.eks.oidc_provider_arn
  oidc_issuer_url    = module.eks.oidc_issuer_url
  secret_arn         = module.secrets_manager.secret_arn
  secret_kms_key_arn = module.secrets_manager.kms_key_arn
  backup_bucket_arn  = module.s3_backups.bucket_arn
  tags               = local.tags
}
