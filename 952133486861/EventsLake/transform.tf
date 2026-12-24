data "archive_file" "transform" {
  type        = "zip"
  source_file = "${path.module}/src/transform/handler.py"
  output_path = "${path.module}/.build/transform.zip"
}

resource "aws_cloudwatch_log_group" "transform" {
  name              = "/aws/lambda/${var.name}-transform"
  retention_in_days = 7
}

resource "aws_lambda_function" "transform" {
  function_name    = "${var.name}-transform"
  role             = aws_iam_role.transform.arn
  runtime          = "python3.12"
  handler          = "handler.handler"
  timeout          = 60
  memory_size      = 256
  filename         = data.archive_file.transform.output_path
  source_code_hash = data.archive_file.transform.output_base64sha256
}
