locals {
  prefix = "${var.name_prefix}-${var.environment}"

  tags = {
    Project     = "orders-api"
    Environment = var.environment
  }

  # One item per function. The rest of the code goes through this map.
  functions = {
    orders = {
      name        = "orders"
      description = "Receives the orders of the API"
      handler     = "LambdaHub.lambda_handler"
      memory      = 1024
      timeout     = 20
      environment = {
        NAME                          = "${var.name_prefix}-${var.environment}-orders"
        AWS_SNS_TOPIC_TARGET_NAME_0   = aws_sns_topic.events.name
        AWS_SNS_TOPIC_TARGET_REGION_0 = var.aws_region
        AWS_SNS_TOPIC_TARGET_ARN_0    = aws_sns_topic.events.arn
        AWS_SQS_QUEUE_TARGET_NAME_0   = aws_sqs_queue.main["notifications"].name
        AWS_SQS_QUEUE_TARGET_REGION_0 = var.aws_region
        AWS_SQS_QUEUE_TARGET_URL_0    = aws_sqs_queue.main["notifications"].url
      }
    }
    notify = {
      name        = "notify"
      description = "Sends the notifications of the queue"
      handler     = "LambdaHub.lambda_handler"
      memory      = 256
      timeout     = 45
      environment = {}
    }
    refund = {
      name        = "refund"
      description = "Refunds an order"
      handler     = "refund.handler"
      memory      = 256
      timeout     = 20
      environment = {
        TABLE_NAME = aws_dynamodb_table.orders.name
      }
    }
  }

  # Each queue has a dead letter queue.
  queues = {
    refunds = {
      visibility_timeout = 120
      max_receive_count  = 3
      dlq_retention      = 604800
    }
    notifications = {
      visibility_timeout = 270
      max_receive_count  = 5
      dlq_retention      = 1209600
    }
  }

  # Route of the API => function that answers it.
  routes = {
    "POST /orders"     = "orders"
    "POST /refunds"    = "refund"
  }

  # Functions the daily rule calls.
  daily = toset(["notify"])
}
