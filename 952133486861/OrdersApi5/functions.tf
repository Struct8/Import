resource "aws_iam_role" "function" {
  for_each = local.functions

  name = "${local.prefix}-${each.value.name}"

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

# Each function writes only to its own log group.
resource "aws_iam_policy" "logs" {
  for_each = local.functions

  name = "${local.prefix}-${each.value.name}-logs"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "WriteLogs"
      Effect   = "Allow"
      Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
      Resource = "${aws_cloudwatch_log_group.function[each.key].arn}:*"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "logs" {
  for_each = local.functions

  role       = aws_iam_role.function[each.key].name
  policy_arn = aws_iam_policy.logs[each.key].arn
}

resource "aws_cloudwatch_log_group" "function" {
  for_each = local.functions

  name              = "/aws/lambda/${local.prefix}-${each.value.name}"
  retention_in_days = var.log_retention_days
  tags              = local.tags
}

resource "aws_lambda_function" "this" {
  for_each = local.functions

  function_name = "${local.prefix}-${each.value.name}"
  description   = each.value.description
  role          = aws_iam_role.function[each.key].arn
  runtime       = var.runtime
  handler       = each.value.handler
  memory_size   = each.value.memory
  timeout       = each.value.timeout
  architectures = ["arm64"]

  s3_bucket = aws_s3_bucket.artifacts.bucket
  s3_key    = aws_s3_object.package[each.key].key

  source_code_hash = data.archive_file.package[each.key].output_base64sha256

  tracing_config {
    mode = "Active"
  }

  dynamic "environment" {
    for_each = length(each.value.environment) > 0 ? [each.value.environment] : []
    content {
      variables = environment.value
    }
  }

  tags = local.tags

  # The pipeline publishes the new packages.
  lifecycle {
    ignore_changes = [s3_key, memory_size]
  }

  depends_on = [aws_cloudwatch_log_group.function]
}
