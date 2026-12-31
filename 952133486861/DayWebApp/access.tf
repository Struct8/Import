resource "aws_secretsmanager_secret" "app" {
  name_prefix             = "${var.project}-app-"
  recovery_window_in_days = 0
}

resource "aws_s3_bucket" "uploads" {
  bucket_prefix = "${var.project}-uploads-"
  force_destroy = true
}

data "aws_iam_policy_document" "app" {
  statement {
    sid       = "ReadSecrets"
    actions   = ["secretsmanager:GetSecretValue"]
    resources = [aws_secretsmanager_secret.app.arn, module.database.cluster_master_user_secret[0].secret_arn]
  }

  statement {
    sid       = "KeepUploads"
    actions   = ["s3:GetObject", "s3:PutObject"]
    resources = ["${aws_s3_bucket.uploads.arn}/*"]
  }
}

resource "aws_iam_policy" "app" {
  name   = "${var.project}-app"
  policy = data.aws_iam_policy_document.app.json
}
