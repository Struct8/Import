resource "aws_glue_catalog_database" "lake" {
  name = "${var.name}_lake"
}

resource "aws_glue_catalog_table" "events" {
  name          = "events"
  database_name = aws_glue_catalog_database.lake.name
  table_type    = "EXTERNAL_TABLE"

  parameters = {
    classification = "json"
  }

  partition_keys {
    name = "day"
    type = "string"
  }

  storage_descriptor {
    location      = "s3://${aws_s3_bucket.zone["raw"].bucket}/events/"
    input_format  = "org.apache.hadoop.mapred.TextInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat"

    ser_de_info {
      serialization_library = "org.openx.data.jsonserde.JsonSerDe"
    }

    dynamic "columns" {
      for_each = local.event_columns

      content {
        name = columns.key
        type = columns.value
      }
    }
  }
}

resource "aws_glue_crawler" "curated" {
  name          = "${var.name}-curated"
  database_name = aws_glue_catalog_database.lake.name
  role          = aws_iam_role.glue.arn
  table_prefix  = "curated_"

  s3_target {
    path = "s3://${aws_s3_bucket.zone["curated"].bucket}/events/"
  }
}

resource "aws_glue_job" "curate" {
  name         = "${var.name}-curate"
  role_arn     = aws_iam_role.glue.arn
  max_capacity = 0.0625
  max_retries  = 0
  timeout      = 10

  command {
    name            = "pythonshell"
    python_version  = "3.9"
    script_location = "s3://${aws_s3_object.job.bucket}/${aws_s3_object.job.key}"
  }

  default_arguments = {
    "--SOURCE" = aws_s3_bucket.zone["raw"].bucket
    "--TARGET" = aws_s3_bucket.zone["curated"].bucket
  }
}

resource "aws_athena_workgroup" "analysts" {
  name          = "${var.name}-analysts"
  force_destroy = true

  configuration {
    enforce_workgroup_configuration = true
    bytes_scanned_cutoff_per_query  = 1073741824

    result_configuration {
      output_location = "s3://${aws_s3_bucket.zone["results"].bucket}/queries/"

      encryption_configuration {
        encryption_option = "SSE_S3"
      }
    }
  }
}

resource "aws_athena_named_query" "by_type" {
  name      = "Events by type"
  workgroup = aws_athena_workgroup.analysts.id
  database  = aws_glue_catalog_database.lake.name
  query     = "SELECT type, count(*) AS events FROM ${aws_glue_catalog_table.events.name} GROUP BY type"
}
