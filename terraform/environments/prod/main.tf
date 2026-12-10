locals {
  name_prefix  = "yggdrasil-prod"
  cluster_name = "yggdrasil-prod-eks"
  tags = {
    Project     = "yggdrasil"
    Environment = "prod"
  }
}

module "vpc" {
  source             = "../../modules/vpc"
  name_prefix        = local.name_prefix
  vpc_cidr           = "10.40.0.0/16"
  availability_zones = ["sa-east-1a", "sa-east-1b", "sa-east-1c"]
  cluster_name       = local.cluster_name
  single_nat_gateway = false
  tags               = local.tags
}

module "eks" {
  source             = "../../modules/eks"
  cluster_name       = local.cluster_name
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  capacity_type      = "ON_DEMAND"
  instance_types     = ["m6i.xlarge"]
  min_size           = 3
  desired_size       = 3
  max_size           = 15
  tags               = local.tags
}

module "documentdb" {
  source                    = "../../modules/documentdb"
  name_prefix               = local.name_prefix
  vpc_id                    = module.vpc.vpc_id
  isolated_subnet_ids       = module.vpc.isolated_subnet_ids
  allowed_security_group_id = module.eks.cluster_security_group_id
  instance_count            = 3
  instance_class            = "db.r6g.large"
  tags                      = local.tags
}

module "elasticache_redis" {
  source                    = "../../modules/elasticache-redis"
  name_prefix               = local.name_prefix
  vpc_id                    = module.vpc.vpc_id
  isolated_subnet_ids       = module.vpc.isolated_subnet_ids
  allowed_security_group_id = module.eks.cluster_security_group_id
  num_cache_clusters        = 3
  node_type                 = "cache.r7g.medium"
  tags                      = local.tags
}

module "secrets_manager" {
  source         = "../../modules/secrets-manager"
  secret_name    = "yggdrasil/prod/runtime"
  documentdb_uri = module.documentdb.connection_uri
  redis_uri      = module.elasticache_redis.connection_uri
  tags           = local.tags
}

module "s3_backups" {
  source         = "../../modules/s3-backups"
  bucket_name    = var.backup_bucket_name
  retention_days = 180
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
