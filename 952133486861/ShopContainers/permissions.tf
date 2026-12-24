# The site reads the product images.
data "aws_iam_policy_document" "web_assets" {
  statement {
    sid       = "ReadAssets"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.assets.arn}/*"]
  }
}

resource "aws_iam_role_policy" "web_assets" {
  name   = "read-assets"
  role   = module.service["web"].task_role_name
  policy = data.aws_iam_policy_document.web_assets.json
}
