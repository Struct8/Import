resource "aws_sqs_queue" "queue_invoices_dead" {
  name                       = "takeover-lab-invoices-dead"
  delay_seconds              = 0
  fifo_queue                 = false
  max_message_size           = 262144
  message_retention_seconds  = 1209600
  receive_wait_time_seconds  = 0
  sqs_managed_sse_enabled    = true
  visibility_timeout_seconds = 30
  tags = {
    Project        = "takeover-lab"
    Name           = "queue_invoices_dead"
    State          = "TakeoverLab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_sqs_queue" "queue_invoices_this_2" {
  name                       = "takeover-lab-invoices"
  delay_seconds              = 0
  fifo_queue                 = false
  max_message_size           = 262144
  message_retention_seconds  = 345600
  receive_wait_time_seconds  = 0
  redrive_policy             = jsonencode({ deadLetterTargetArn = aws_sqs_queue.queue_invoices_dead.arn, maxReceiveCount = 5 })
  sqs_managed_sse_enabled    = true
  visibility_timeout_seconds = 90
  tags = {
    Project        = "takeover-lab"
    Name           = "queue_invoices_this_2"
    State          = "TakeoverLab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_sqs_queue" "queue_orders_dead" {
  name                       = "takeover-lab-orders-dead"
  delay_seconds              = 0
  fifo_queue                 = false
  max_message_size           = 262144
  message_retention_seconds  = 1209600
  receive_wait_time_seconds  = 0
  sqs_managed_sse_enabled    = true
  visibility_timeout_seconds = 30
  tags = {
    Project        = "takeover-lab"
    Name           = "queue_orders_dead"
    State          = "TakeoverLab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_sqs_queue" "queue_orders_this_2" {
  name                       = "takeover-lab-orders"
  delay_seconds              = 0
  fifo_queue                 = false
  max_message_size           = 262144
  message_retention_seconds  = 345600
  receive_wait_time_seconds  = 0
  redrive_policy             = jsonencode({ deadLetterTargetArn = aws_sqs_queue.queue_orders_dead.arn, maxReceiveCount = 3 })
  sqs_managed_sse_enabled    = true
  visibility_timeout_seconds = 60
  tags = {
    Project        = "takeover-lab"
    Name           = "queue_orders_this_2"
    State          = "TakeoverLab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_sqs_queue" "shipping" {
  name                              = "shipping"
  delay_seconds                     = 0
  fifo_queue                        = false
  kms_data_key_reuse_period_seconds = 300
  max_message_size                  = 262144
  message_retention_seconds         = 345600
  receive_wait_time_seconds         = 0
  sqs_managed_sse_enabled           = true
  visibility_timeout_seconds        = 30
  tags = {
    Name           = "shipping"
    State          = "TakeoverLab"
    Struct8Creator = "Contato Struct"
  }
}

data "aws_iam_policy_document" "aws_sqs_queue_policy_queue_orders_this_2_st_TakeoverLab_doc" {
  statement {
    sid    = "EventsTopic"
    effect = "Allow"
    principals {
      identifiers = ["sns.amazonaws.com"]
      type        = "Service"
    }
    actions   = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.queue_orders_this_2.arn]
    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_sns_topic.events_2.arn]
    }
  }
}

resource "aws_sqs_queue_policy" "aws_sqs_queue_policy_queue_orders_this_2_st_TakeoverLab" {
  policy    = data.aws_iam_policy_document.aws_sqs_queue_policy_queue_orders_this_2_st_TakeoverLab_doc.json
  queue_url = aws_sqs_queue.queue_orders_this_2.id
}

data "aws_iam_policy_document" "aws_sqs_queue_policy_shipping_st_TakeoverLab_doc" {
  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"
    principals {
      identifiers = ["*"]
      type        = "*"
    }
    actions   = ["sqs:*"]
    resources = [aws_sqs_queue.shipping.arn]
    condition {
      test     = "Bool"
      values   = [false]
      variable = "aws:SecureTransport"
    }
  }
}

resource "aws_sqs_queue_policy" "aws_sqs_queue_policy_shipping_st_TakeoverLab" {
  policy    = data.aws_iam_policy_document.aws_sqs_queue_policy_shipping_st_TakeoverLab_doc.json
  queue_url = aws_sqs_queue.shipping.id
}

resource "aws_sns_topic" "audit" {
  name = "takeover-lab-audit"
  tags = {
    Project        = "takeover-lab"
    Name           = "audit"
    State          = "TakeoverLab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_sns_topic" "events_2" {
  name = "takeover-lab-events"
  tags = {
    Project        = "takeover-lab"
    Name           = "events_2"
    State          = "TakeoverLab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_sns_topic_subscription" "orders" {
  endpoint             = aws_sqs_queue.queue_orders_this_2.arn
  protocol             = "sqs"
  raw_message_delivery = true
  topic_arn            = aws_sns_topic.events_2.arn
}
