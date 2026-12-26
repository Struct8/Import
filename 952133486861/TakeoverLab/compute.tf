resource "aws_lambda_event_source_mapping" "orders" {
  function_name    = aws_lambda_function.takeover-lab-worker.arn
  batch_size       = 5
  event_source_arn = aws_sqs_queue.queue_orders_this_2.arn
  tags = {
    Project        = "takeover-lab"
    Name           = "orders"
    State          = "TakeoverLab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_lambda_function" "takeover-lab-worker" {
  function_name                  = "takeover-lab-worker"
  filename                       = data.archive_file.worker.output_path
  handler                        = "handler.handler"
  memory_size                    = 128
  publish                        = false
  reserved_concurrent_executions = -1
  role                           = aws_iam_role.worker.arn
  runtime                        = "python3.12"
  source_code_hash               = data.archive_file.worker.output_base64sha256
  timeout                        = 10
  environment {
    variables = {
      AWS_SQS_QUEUE_NAME_0 = "shipping"
      TABLE_NAME           = aws_dynamodb_table.takeover-lab-orders.name
    }
  }
  tags = {
    Project        = "takeover-lab"
    Name           = "takeover-lab-worker"
    State          = "TakeoverLab"
    Struct8Creator = "Contato Struct"
  }
  depends_on = [aws_iam_role_policy_attachment.lambda_function_takeover-lab-worker_st_TakeoverLab_attach, aws_iam_role_policy_attachment.takeover-lab-worker_attach_takeover-lab-worker]
}
