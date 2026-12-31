data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

data "aws_caller_identity" "current" {}

locals {
  name = "${var.project_name}-${var.environment}"
  azs  = slice(data.aws_availability_zones.available.names, 0, 2)

  cluster_name  = "${local.name}-eks"
  db_identifier = "${local.name}-pg"
  bucket_name   = "${local.name}-app-${data.aws_caller_identity.current.account_id}"

  # Kubernetes identities that receive an IAM role through IRSA.
  app_namespace                    = "app"
  app_service_account              = "app-sa"
  external_secrets_namespace       = "external-secrets"
  external_secrets_service_account = "external-secrets"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}
