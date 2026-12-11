resource "aws_sqs_queue" "rename-test-four" {
  name                              = "rename-test-four"
  delay_seconds                     = 0
  fifo_queue                        = false
  kms_data_key_reuse_period_seconds = 300
  max_message_size                  = 262144
  message_retention_seconds         = 345600
  receive_wait_time_seconds         = 0
  sqs_managed_sse_enabled           = true
  visibility_timeout_seconds        = 30
  tags = {
    Name           = "rename-test-four"
    State          = "boundary-lab"
    Struct8Creator = "Contato Struct"
  }
}

data "aws_iam_policy_document" "aws_sqs_queue_policy_rename-test-four_st_boundary-lab_doc" {
  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"
    principals {
      identifiers = ["*"]
      type        = "*"
    }
    actions   = ["sqs:*"]
    resources = [aws_sqs_queue.rename-test-four.arn]
    condition {
      test     = "Bool"
      values   = [false]
      variable = "aws:SecureTransport"
    }
  }
}

resource "aws_sqs_queue_policy" "aws_sqs_queue_policy_rename-test-four_st_boundary-lab" {
  policy    = data.aws_iam_policy_document.aws_sqs_queue_policy_rename-test-four_st_boundary-lab_doc.json
  queue_url = aws_sqs_queue.rename-test-four.id
}
