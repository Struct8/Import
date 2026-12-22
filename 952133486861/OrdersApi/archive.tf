# Written before the map of functions, and kept apart from it.
resource "aws_iam_role" "archive" {
  name = "${local.prefix}-archive"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })

  tags = local.tags
}

resource "aws_iam_policy" "archive_table" {
  name = "${local.prefix}-archive-orders"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "ReadOneOrder"
      Effect   = "Allow"
      Action   = ["dynamodb:GetItem"]
      Resource = aws_dynamodb_table.orders.arn
    }]
  })
}

resource "aws_iam_role_policy_attachment" "archive_table" {
  role       = aws_iam_role.archive.name
  policy_arn = aws_iam_policy.archive_table.arn
}

resource "aws_lambda_function" "archive" {
  function_name = "${local.prefix}-archive"
  description   = "Archives an order on request"
  role          = aws_iam_role.archive.arn
  runtime       = var.runtime
  handler       = "archive.handler"
  memory_size   = 128
  timeout       = 15
  s3_bucket     = aws_s3_bucket.artifacts.bucket
  s3_key        = aws_s3_object.package["archive"].key

  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.orders.name
      LOG_LEVEL  = "info"
    }
  }

  tags = local.tags
}
