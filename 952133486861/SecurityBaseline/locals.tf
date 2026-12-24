data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

data "aws_region" "current" {}

locals {
  name       = "s8a8"
  account_id = data.aws_caller_identity.current.account_id
  root       = "arn:${data.aws_partition.current.partition}:iam::${local.account_id}:root"
  trail_arn  = "arn:${data.aws_partition.current.partition}:cloudtrail:${data.aws_region.current.region}:${local.account_id}:trail/${local.name}-account"

  tags = {
    Project    = local.name
    Compliance = "baseline"
    Owner      = "security"
  }

  # What the account must hear about: a metric filter and an alarm for each.
  watched = {
    root-login = {
      pattern     = "{ $.userIdentity.type = \"Root\" && $.eventType != \"AwsServiceEvent\" }"
      description = "Somebody used the root user"
      threshold   = 1
    }
    denied-calls = {
      pattern     = "{ ($.errorCode = \"*UnauthorizedOperation\") || ($.errorCode = \"AccessDenied*\") }"
      description = "Many calls were denied in five minutes"
      threshold   = 20
    }
    trail-stopped = {
      pattern     = "{ ($.eventName = StopLogging) || ($.eventName = DeleteTrail) }"
      description = "Somebody stopped the trail"
      threshold   = 1
    }
    key-disabled = {
      pattern     = "{ ($.eventSource = kms.amazonaws.com) && (($.eventName = DisableKey) || ($.eventName = ScheduleKeyDeletion)) }"
      description = "A key was disabled or its deletion was scheduled"
      threshold   = 1
    }
  }
}
