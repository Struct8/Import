locals {
  # One package per function.
  packages = toset(["orders", "notify", "report", "archive"])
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

  source {
    filename = "${each.key}.py"
    content  = <<-PY
      import json


      def handler(event, context):
          return {"statusCode": 200, "body": json.dumps({"function": "${each.key}"})}
    PY
  }
}

resource "aws_s3_object" "package" {
  for_each = local.packages

  bucket      = aws_s3_bucket.artifacts.bucket
  key         = "${each.key}/${var.release}.zip"
  source      = data.archive_file.package[each.key].output_path
  source_hash = data.archive_file.package[each.key].output_base64sha256
}
