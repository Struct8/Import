data "aws_region" "current" {}

data "aws_caller_identity" "current" {}

# Code of the function: the folder LambdaFiles/LambdaHub of the GitHub
# repository Struct8/CloudMan. The run clones the repository into
# .external_modules/CloudMan before Terraform starts.
data "archive_file" "archive_CloudMan_Function3-test" {
  type        = "zip"
  source_dir  = "${path.module}/.external_modules/CloudMan/LambdaFiles/LambdaHub"
  output_path = "${path.module}/CloudMan_Function3-test.zip"
}

resource "aws_iam_role" "Function3-test_role" {
  name = "Function3-test_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = { Service = "lambda.amazonaws.com" }
      }
    ]
  })

  force_detach_policies = false
  max_session_duration  = 3600
  path                  = "/"

  tags = {
    Name = "Function3-test_role"
  }
}

# Access of the function to the bucket my-bucket-test: the bucket itself and
# its objects.
data "aws_iam_policy_document" "lambda_function_Function3-test_st_Import_doc" {
  statement {
    sid       = "AllowBucketLevelActions"
    effect    = "Allow"
    actions   = ["s3:GetBucketLocation", "s3:ListBucket"]
    resources = [aws_s3_bucket.my-bucket-test.arn]
  }

  statement {
    sid       = "AllowObjectCRUD"
    effect    = "Allow"
    actions   = ["s3:DeleteObject", "s3:GetObject", "s3:PutObject"]
    resources = ["${aws_s3_bucket.my-bucket-test.arn}/*"]
  }
}

resource "aws_iam_policy" "lambda_function_Function3-test_st_Import" {
  name        = "lambda_function_Function3-test_st_Import"
  description = "Access Policy for Function3-test"
  policy      = data.aws_iam_policy_document.lambda_function_Function3-test_st_Import_doc.json
}

resource "aws_iam_role_policy_attachment" "lambda_function_Function3-test_st_Import_attach" {
  role       = aws_iam_role.Function3-test_role.name
  policy_arn = aws_iam_policy.lambda_function_Function3-test_st_Import.arn
}

resource "aws_lambda_function" "Function3-test" {
  function_name = "Function3-test"
  role          = aws_iam_role.Function3-test_role.arn

  filename         = data.archive_file.archive_CloudMan_Function3-test.output_path
  source_code_hash = data.archive_file.archive_CloudMan_Function3-test.output_base64sha256
  handler          = "LambdaHub.lambda_handler"
  runtime          = "python3.13"
  architectures    = ["arm64"]

  memory_size                    = 3008
  timeout                        = 30
  publish                        = false
  reserved_concurrent_executions = -1

  environment {
    variables = {
      NAME                 = "Function3-test"
      REGION               = data.aws_region.current.region
      ACCOUNT              = data.aws_caller_identity.current.account_id
      AWS_S3_BUCKET_NAME_0 = aws_s3_bucket.my-bucket-test.bucket
    }
  }

  tags = {
    Name = "Function3-test"
  }

  depends_on = [aws_iam_role_policy_attachment.lambda_function_Function3-test_st_Import_attach]
}
