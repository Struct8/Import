# Each function sends its traces to X-Ray.
resource "aws_iam_policy" "traces" {
  name = "${local.prefix}-traces"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "WriteTraces"
      Effect   = "Allow"
      Action   = ["xray:PutTraceSegments", "xray:PutTelemetryRecords"]
      Resource = "*"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "traces" {
  for_each = local.functions

  role       = aws_iam_role.function[each.key].name
  policy_arn = aws_iam_policy.traces.arn
}

# The group the diagram reads the traces of.
resource "aws_xray_group" "functions" {
  group_name        = "${local.prefix}-functions"
  filter_expression = join(" OR ", [for key in keys(local.functions) : "service(\"${local.prefix}-${key}\")"])
  tags              = local.tags
}
