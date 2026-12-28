# The log group of the ECS cluster was created outside this code.
resource "aws_cloudwatch_log_group" "cluster" {
  name              = "/aws/ecs/containerinsights/s8a3-cluster/performance"
  retention_in_days = 30
  tags              = local.tags
}
