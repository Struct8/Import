# Application: a DynamoDB table and a Lambda function that only reads items of
# that table (dynamodb:GetItem). The function is not in the VPC.

# Table of the application's items, billed by request.
resource "aws_dynamodb_table" "items" {
  name         = "${local.name}-items"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "item_id"

  attribute {
    name = "item_id"
    type = "S"
  }

  # Items expire at the epoch time in seconds held by expires_at.
  ttl {
    attribute_name = "expires_at"
    enabled        = true
  }
}

# Role of the function.
data "aws_iam_policy_document" "lambda_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "reader" {
  name               = "${local.name}-reader"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

# Logs of the function.
resource "aws_iam_role_policy_attachment" "reader_logs" {
  role       = aws_iam_role.reader.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# The function reads items of the table, and nothing else of DynamoDB.
resource "aws_iam_policy" "reader_items" {
  name        = "${local.name}-reader-items"
  description = "GetItem on the items table only"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "GetItemOnly"
        Effect   = "Allow"
        Action   = ["dynamodb:GetItem"]
        Resource = aws_dynamodb_table.items.arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "reader_items" {
  role       = aws_iam_role.reader.name
  policy_arn = aws_iam_policy.reader_items.arn
}

# The function reads objects of the bucket, and does not write them.
resource "aws_iam_policy" "lambda_function_s8imp-dev-reader_st_Import" {
  name        = "lambda_function_s8imp-dev-reader_st_Import"
  description = "Access Policy for s8imp-dev-reader"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ReadObjects"
        Effect   = "Allow"
        Action   = ["s3:GetObject"]
        Resource = "${aws_s3_bucket.my-bucket-test.arn}/*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_function_s8imp-dev-reader_st_Import_attach" {
  role       = aws_iam_role.reader.name
  policy_arn = aws_iam_policy.lambda_function_s8imp-dev-reader_st_Import.arn
}

# Code of the function, packed at plan time.
data "archive_file" "reader" {
  type        = "zip"
  output_path = "${path.module}/build/reader.zip"

  source {
    filename = "index.py"
    content  = <<-PY
      import json
      import os

      import boto3

      table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])


      def handler(event, context):
          item = table.get_item(Key={"item_id": event["item_id"]}).get("Item")
          return {"statusCode": 200 if item else 404, "body": json.dumps(item, default=str)}
    PY
  }
}

resource "aws_lambda_function" "reader" {
  function_name    = "${local.name}-reader"
  role             = aws_iam_role.reader.arn
  runtime          = "python3.12"
  handler          = "index.handler"
  filename         = data.archive_file.reader.output_path
  source_code_hash = data.archive_file.reader.output_base64sha256
  timeout          = 20

  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.items.name
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.reader_logs,
    aws_iam_role_policy_attachment.lambda_function_s8imp-dev-reader_st_Import_attach,
  ]
}
