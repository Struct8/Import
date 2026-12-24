# -- One role per service, all with the same trust document ------------------

locals {
  trusted = {
    delivery  = "firehose.amazonaws.com"
    transform = "lambda.amazonaws.com"
    glue      = "glue.amazonaws.com"
    daily     = "states.amazonaws.com"
    scheduler = "scheduler.amazonaws.com"
  }
}

data "aws_iam_policy_document" "trust" {
  for_each = local.trusted

  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = [each.value]
    }
  }
}

resource "aws_iam_role" "delivery" {
  name               = "${var.name}-delivery"
  assume_role_policy = data.aws_iam_policy_document.trust["delivery"].json
}

resource "aws_iam_role" "transform" {
  name               = "${var.name}-transform"
  assume_role_policy = data.aws_iam_policy_document.trust["transform"].json
}

resource "aws_iam_role" "glue" {
  name               = "${var.name}-glue"
  assume_role_policy = data.aws_iam_policy_document.trust["glue"].json
}

resource "aws_iam_role" "daily" {
  name               = "${var.name}-daily"
  assume_role_policy = data.aws_iam_policy_document.trust["daily"].json
}

resource "aws_iam_role" "scheduler" {
  name               = "${var.name}-scheduler"
  assume_role_policy = data.aws_iam_policy_document.trust["scheduler"].json
}

# -- Firehose ----------------------------------------------------------------

data "aws_iam_policy_document" "delivery" {
  statement {
    sid       = "ReadStream"
    actions   = ["kinesis:DescribeStream", "kinesis:GetShardIterator", "kinesis:GetRecords", "kinesis:ListShards"]
    resources = [aws_kinesis_stream.events.arn]
  }

  statement {
    sid       = "WriteRaw"
    actions   = ["s3:AbortMultipartUpload", "s3:GetBucketLocation", "s3:GetObject", "s3:ListBucket", "s3:ListBucketMultipartUploads", "s3:PutObject"]
    resources = flatten([for zone in ["raw", "audit"] : [aws_s3_bucket.zone[zone].arn, "${aws_s3_bucket.zone[zone].arn}/*"]])
  }

  statement {
    sid       = "Transform"
    actions   = ["lambda:InvokeFunction", "lambda:GetFunctionConfiguration"]
    resources = ["${aws_lambda_function.transform.arn}:*"]
  }

  statement {
    sid       = "Log"
    actions   = ["logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.delivery.arn}:*"]
  }
}

resource "aws_iam_role_policy" "delivery" {
  name   = "deliver"
  role   = aws_iam_role.delivery.id
  policy = data.aws_iam_policy_document.delivery.json
}

data "aws_iam_policy_document" "transform" {
  statement {
    sid       = "Log"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.transform.arn}:*"]
  }
}

resource "aws_iam_role_policy" "transform" {
  name   = "log"
  role   = aws_iam_role.transform.id
  policy = data.aws_iam_policy_document.transform.json
}

# -- Glue --------------------------------------------------------------------

data "aws_iam_policy_document" "glue" {
  statement {
    sid       = "ReadLake"
    actions   = ["s3:GetObject", "s3:ListBucket"]
    resources = flatten([for zone in ["raw", "curated"] : [aws_s3_bucket.zone[zone].arn, "${aws_s3_bucket.zone[zone].arn}/*"]])
  }

  statement {
    sid       = "WriteCurated"
    actions   = ["s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.zone["curated"].arn}/*", "${aws_s3_bucket.zone["raw"].arn}/*"]
  }
}

resource "aws_iam_role_policy" "glue" {
  name   = "lake"
  role   = aws_iam_role.glue.id
  policy = data.aws_iam_policy_document.glue.json
}

resource "aws_iam_role_policy_attachment" "glue" {
  role       = aws_iam_role.glue.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

# -- The daily run -----------------------------------------------------------

data "aws_iam_policy_document" "daily" {
  statement {
    sid       = "RunJob"
    actions   = ["glue:StartJobRun", "glue:GetJobRun", "glue:GetJobRuns", "glue:BatchStopJobRun"]
    resources = [aws_glue_job.curate.arn]
  }

  statement {
    sid       = "Query"
    actions   = ["athena:StartQueryExecution", "athena:GetQueryExecution", "athena:StopQueryExecution"]
    resources = [aws_athena_workgroup.analysts.arn]
  }

  statement {
    sid     = "Catalog"
    actions = ["glue:GetDatabase", "glue:GetTable", "glue:GetPartitions", "glue:BatchCreatePartition"]
    resources = [
      "arn:aws:glue:${var.region}:${local.account_id}:catalog",
      aws_glue_catalog_database.lake.arn,
      aws_glue_catalog_table.events.arn
    ]
  }

  statement {
    sid       = "Files"
    actions   = ["s3:GetBucketLocation", "s3:GetObject", "s3:ListBucket", "s3:PutObject"]
    resources = flatten([for zone in ["raw", "results"] : [aws_s3_bucket.zone[zone].arn, "${aws_s3_bucket.zone[zone].arn}/*"]])
  }

  statement {
    sid       = "Tell"
    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.ready.arn]
  }

  statement {
    sid = "Log"
    actions = [
      "logs:CreateLogDelivery", "logs:GetLogDelivery", "logs:UpdateLogDelivery", "logs:DeleteLogDelivery",
      "logs:ListLogDeliveries", "logs:PutResourcePolicy", "logs:DescribeResourcePolicies", "logs:DescribeLogGroups"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "daily" {
  name   = "run"
  role   = aws_iam_role.daily.id
  policy = data.aws_iam_policy_document.daily.json
}

data "aws_iam_policy_document" "scheduler" {
  statement {
    actions   = ["states:StartExecution"]
    resources = [aws_sfn_state_machine.daily.arn]
  }
}

resource "aws_iam_role_policy" "scheduler" {
  name   = "start"
  role   = aws_iam_role.scheduler.id
  policy = data.aws_iam_policy_document.scheduler.json
}
