resource "aws_cloudwatch_log_metric_filter" "watched" {
  for_each = local.watched

  name           = "${local.name}-${each.key}"
  log_group_name = aws_cloudwatch_log_group.trail.name
  pattern        = each.value.pattern

  metric_transformation {
    name      = each.key
    namespace = "${local.name}/Trail"
    value     = "1"
  }
}

resource "aws_cloudwatch_metric_alarm" "watched" {
  for_each = local.watched

  alarm_name          = "${local.name}-${each.key}"
  alarm_description   = each.value.description
  namespace           = aws_cloudwatch_log_metric_filter.watched[each.key].metric_transformation[0].namespace
  metric_name         = aws_cloudwatch_log_metric_filter.watched[each.key].metric_transformation[0].name
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = each.value.threshold
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.security.arn]
}

resource "aws_cloudwatch_metric_alarm" "findings_waiting" {
  alarm_name          = "${local.name}-findings-waiting"
  alarm_description   = "Nobody has read the findings for an hour"
  namespace           = "AWS/SQS"
  metric_name         = "ApproximateAgeOfOldestMessage"
  dimensions          = { QueueName = aws_sqs_queue.findings.name }
  statistic           = "Maximum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1800
  comparison_operator = "GreaterThanThreshold"
  alarm_actions       = [aws_sns_topic.security.arn]
  ok_actions          = [aws_sns_topic.security.arn]
}

resource "aws_cloudwatch_event_rule" "policy_change" {
  name        = "${local.name}-policy-change"
  description = "Somebody changed who may do what"

  event_pattern = jsonencode({
    source        = ["aws.iam"]
    "detail-type" = ["AWS API Call via CloudTrail"]
    detail = {
      eventName = ["AttachRolePolicy", "PutRolePolicy", "CreatePolicyVersion"]
    }
  })
}

resource "aws_cloudwatch_event_target" "policy_change" {
  rule      = aws_cloudwatch_event_rule.policy_change.name
  target_id = "security-topic"
  arn       = aws_sns_topic.security.arn

  input_transformer {
    input_paths = {
      who  = "$.detail.userIdentity.arn"
      what = "$.detail.eventName"
    }
    input_template = "\"<who> called <what>\""
  }
}
