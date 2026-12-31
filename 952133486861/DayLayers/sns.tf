# Creating SNS topic that receives the alerts of the application tier
data "aws_caller_identity" "current" {}

resource "aws_sns_topic" "app-alerts" {
  name = "app-alerts"

  tags = {
    Name = "app-alerts"
  }
}

# Topic policy: the default permissions of the account, and only HTTPS to publish
data "aws_iam_policy_document" "app-alerts" {
  statement {
    sid    = "DefaultAccountAccess"
    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = ["*"]
    }
    actions = [
      "SNS:AddPermission",
      "SNS:DeleteTopic",
      "SNS:GetTopicAttributes",
      "SNS:ListSubscriptionsByTopic",
      "SNS:Publish",
      "SNS:RemovePermission",
      "SNS:SetTopicAttributes",
      "SNS:Subscribe",
    ]
    resources = [aws_sns_topic.app-alerts.arn]
    condition {
      test     = "StringEquals"
      variable = "AWS:SourceOwner"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }

  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"
    principals {
      type        = "*"
      identifiers = ["*"]
    }
    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.app-alerts.arn]
    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_sns_topic_policy" "app-alerts" {
  arn    = aws_sns_topic.app-alerts.arn
  policy = data.aws_iam_policy_document.app-alerts.json
}
