# Access of the application to its bucket. A root-level policy on purpose:
# not every resource of a modular project lives inside a module.
data "aws_iam_policy_document" "app_s3" {
  statement {
    sid       = "ListBucket"
    actions   = ["s3:ListBucket"]
    resources = [module.app_bucket.s3_bucket_arn]
  }

  statement {
    sid       = "ReadWriteObjects"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${module.app_bucket.s3_bucket_arn}/*"]
  }
}

resource "aws_iam_policy" "app_s3" {
  name        = "${local.name}-app-s3"
  description = "Read and write access of the application to its bucket"
  policy      = data.aws_iam_policy_document.app_s3.json
}

# Access of the application to the orders table and its indexes.
data "aws_iam_policy_document" "orders-access" {
  statement {
    sid     = "OrdersTable"
    actions = ["dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:Query"]
    resources = [
      aws_dynamodb_table.s8eks-dev-orders.arn,
      "${aws_dynamodb_table.s8eks-dev-orders.arn}/index/*",
    ]
  }
}

resource "aws_iam_policy" "orders-access" {
  name   = "${local.name}-orders-access"
  policy = data.aws_iam_policy_document.orders-access.json
}

# IAM role assumed by the application's Kubernetes service account.
module "app_irsa" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts"
  version = "6.12.0"

  name            = "${local.name}-app"
  use_name_prefix = false

  oidc_providers = {
    main = {
      provider_arn               = module.eks.oidc_provider_arn
      namespace_service_accounts = ["${local.app_namespace}:${local.app_service_account}"]
    }
  }

  policies = {
    s3     = aws_iam_policy.app_s3.arn
    orders = aws_iam_policy.orders-access.arn
  }
}

# IAM role assumed by the External Secrets Operator, limited to the database secret.
module "external_secrets_irsa" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts"
  version = "6.12.0"

  name            = "${local.name}-external-secrets"
  use_name_prefix = false

  attach_external_secrets_policy        = true
  external_secrets_secrets_manager_arns = [module.rds.db_instance_master_user_secret_arn]

  oidc_providers = {
    main = {
      provider_arn               = module.eks.oidc_provider_arn
      namespace_service_accounts = ["${local.external_secrets_namespace}:${local.external_secrets_service_account}"]
    }
  }
}
