provider "aws" {
  region = var.region
}

module "vpc" {
  source  = "cloudposse/vpc/aws"
  version = "2.2.0"

  ipv4_primary_cidr_block = "172.16.0.0/16"

  context = module.this.context
}

module "subnets" {
  source  = "cloudposse/dynamic-subnets/aws"
  version = "2.4.2"

  availability_zones   = var.availability_zones
  vpc_id               = module.vpc.vpc_id
  igw_id               = [module.vpc.igw_id]
  ipv4_cidr_block      = [module.vpc.vpc_cidr_block]
  nat_gateway_enabled  = false
  nat_instance_enabled = false

  context = module.this.context
}

module "elasticsearch" {
  source = "./modules/elasticsearch"

  security_groups                = [module.vpc.vpc_default_security_group_id]
  vpc_id                         = module.vpc.vpc_id
  subnet_ids                     = module.subnets.private_subnet_ids
  zone_awareness_enabled         = var.zone_awareness_enabled
  elasticsearch_version          = var.elasticsearch_version
  instance_type                  = var.instance_type
  instance_count                 = var.instance_count
  encrypt_at_rest_enabled        = var.encrypt_at_rest_enabled
  dedicated_master_enabled       = var.dedicated_master_enabled
  dedicated_master_count         = 3
  dedicated_master_type          = "m6g.large.elasticsearch"
  warm_enabled                   = true
  warm_count                     = 2
  warm_type                      = "ultrawarm1.medium.elasticsearch"
  create_iam_service_linked_role = var.create_iam_service_linked_role
  kibana_subdomain_name          = var.kibana_subdomain_name
  ebs_volume_size                = var.ebs_volume_size
  dns_zone_id                    = var.dns_zone_id
  kibana_hostname_enabled        = var.kibana_hostname_enabled
  domain_hostname_enabled        = var.domain_hostname_enabled
  automated_snapshot_start_hour  = 3

  advanced_options = {
    "rest.action.multi.allow_explicit_index" = "true"
  }

  context = module.this.context
}

data "aws_caller_identity" "current" {}

resource "aws_sns_topic" "search-alerts" {
  name = "${module.this.id}-search-alerts"
}

data "aws_iam_policy_document" "search-alerts" {
  # Same permissions as the default policy AWS gives a topic
  statement {
    sid    = "DefaultAccountAccess"
    effect = "Allow"

    actions = [
      "SNS:AddPermission",
      "SNS:DeleteTopic",
      "SNS:GetTopicAttributes",
      "SNS:ListSubscriptionsByTopic",
      "SNS:Publish",
      "SNS:RemovePermission",
      "SNS:SetTopicAttributes",
      "SNS:Subscribe"
    ]

    resources = [aws_sns_topic.search-alerts.arn]

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceOwner"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }

  statement {
    sid       = "DenyInsecureTransport"
    effect    = "Deny"
    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.search-alerts.arn]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_sns_topic_policy" "search-alerts" {
  arn    = aws_sns_topic.search-alerts.arn
  policy = data.aws_iam_policy_document.search-alerts.json
}

resource "aws_cloudwatch_metric_alarm" "search-storage-low" {
  alarm_name          = "${module.this.id}-search-storage-low"
  namespace           = "AWS/ES"
  metric_name         = "FreeStorageSpace"
  statistic           = "Minimum"
  comparison_operator = "LessThanThreshold"
  threshold           = 5000
  period              = 300
  evaluation_periods  = 1
  alarm_actions       = [aws_sns_topic.search-alerts.arn]

  dimensions = {
    ClientId   = data.aws_caller_identity.current.account_id
    DomainName = module.elasticsearch.domain_name
  }
}
