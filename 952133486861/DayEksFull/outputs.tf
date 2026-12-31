output "region" {
  value = var.aws_region
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "cluster_name" {
  value = module.eks.cluster_name
}

output "oidc_provider_arn" {
  value = module.eks.oidc_provider_arn
}

output "db_endpoint" {
  value = module.rds.db_instance_address
}

output "db_master_user_secret_arn" {
  value = module.rds.db_instance_master_user_secret_arn
}

output "bucket_name" {
  value = module.app_bucket.s3_bucket_id
}

output "app_role_arn" {
  value = module.app_irsa.arn
}

output "external_secrets_role_arn" {
  value = module.external_secrets_irsa.arn
}

output "kubeconfig_command" {
  value = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.eks.cluster_name}"
}
