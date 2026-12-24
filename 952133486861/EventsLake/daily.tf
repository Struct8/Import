resource "aws_sns_topic" "ready" {
  name = "${var.name}-ready"
}

resource "aws_cloudwatch_log_group" "daily" {
  name              = "/aws/vendedlogs/states/${var.name}-daily"
  retention_in_days = 7
}

resource "aws_sfn_state_machine" "daily" {
  name     = "${var.name}-daily"
  role_arn = aws_iam_role.daily.arn

  definition = templatefile("${path.module}/definitions/daily.asl.json.tftpl", {
    job       = aws_glue_job.curate.name
    database  = aws_glue_catalog_database.lake.name
    table     = aws_glue_catalog_table.events.name
    workgroup = aws_athena_workgroup.analysts.name
    topic     = aws_sns_topic.ready.arn
  })

  logging_configuration {
    log_destination        = "${aws_cloudwatch_log_group.daily.arn}:*"
    include_execution_data = false
    level                  = "ERROR"
  }

  depends_on = [aws_iam_role_policy.daily]
}

resource "aws_scheduler_schedule" "daily" {
  name                         = "${var.name}-daily"
  schedule_expression          = "cron(0 5 * * ? *)"
  schedule_expression_timezone = "America/Sao_Paulo"

  flexible_time_window {
    mode                      = "FLEXIBLE"
    maximum_window_in_minutes = 15
  }

  target {
    arn      = aws_sfn_state_machine.daily.arn
    role_arn = aws_iam_role.scheduler.arn
    input    = jsonencode({ source = "schedule" })

    retry_policy {
      maximum_retry_attempts = 2
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "late" {
  alarm_name          = "${var.name}-stream-late"
  alarm_description   = "Firehose is more than ten minutes behind the stream"
  namespace           = "AWS/Firehose"
  metric_name         = "DataFreshness"
  dimensions          = { DeliveryStreamName = aws_kinesis_firehose_delivery_stream.events.name }
  statistic           = "Maximum"
  period              = 300
  evaluation_periods  = 2
  threshold           = 600
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.ready.arn]
}
