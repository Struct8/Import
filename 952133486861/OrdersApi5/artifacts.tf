locals {
  # One package per function.
  packages = toset(["orders", "notify", "report", "archive"])

  # Packages with the code of the Lambda Hub. The others have their own.
  hub_packages = toset(["orders", "notify"])
}

# The Lambda Hub, at a fixed commit of its repository.
module "hub" {
  source = "git::https://github.com/Struct8/CloudMan.git//LambdaFiles/LambdaHub?ref=8ebafce76910b69b92bff11578802dee66070aea"
}

resource "aws_s3_bucket" "artifacts" {
  bucket        = var.artifacts_bucket
  force_destroy = true
  tags          = local.tags
}

data "archive_file" "package" {
  for_each = local.packages

  type        = "zip"
  output_path = "${path.module}/build/${each.key}.zip"

  source_dir = contains(local.hub_packages, each.key) ? "${path.root}/.terraform/modules/hub/LambdaFiles/LambdaHub" : null

  dynamic "source" {
    for_each = contains(local.hub_packages, each.key) ? [] : [each.key]
    content {
      filename = "${source.value}.py"
      content  = <<-PY
        import json


        def handler(event, context):
            return {"statusCode": 200, "body": json.dumps({"function": "${source.value}"})}
      PY
    }
  }
}

resource "aws_s3_object" "package" {
  for_each = local.packages

  bucket      = aws_s3_bucket.artifacts.bucket
  key         = "${each.key}/${var.release}.zip"
  source      = data.archive_file.package[each.key].output_path
  source_hash = data.archive_file.package[each.key].output_base64sha256
}
