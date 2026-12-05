resource "aws_cloudwatch_log_group" "dns-queries" {
  name              = "/aws/route53resolver/qlog-pedidos"
  log_group_class   = "STANDARD"
  retention_in_days = 30
  skip_destroy      = false
  tags = {
    Name           = "dns-queries"
    State          = "dns-query-logging"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_cloudwatch_log_resource_policy" "dns-queries_logdelivery" {
  policy_document = jsonencode({
  Version = "2012-10-17"
  Statement = [{
    Sid       = "AWSLogDeliveryWrite"
    Effect    = "Allow"
    Principal = { Service = "delivery.logs.amazonaws.com" }
    Action    = ["logs:CreateLogStream", "logs:PutLogEvents"]
    Resource  = "${aws_cloudwatch_log_group.dns-queries.arn}:log-stream:*"
    Condition = {
      StringEquals = { "aws:SourceAccount" = "${data.aws_caller_identity.current.account_id}" }
      ArnLike      = { "aws:SourceArn" = "arn:aws:logs:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:*" }
    }
  }]
})
  resource_arn = aws_cloudwatch_log_group.dns-queries.arn
}
