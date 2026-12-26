resource "aws_cloudwatch_log_group" "worker" {
  name              = "/aws/lambda/takeover-lab-worker"
  retention_in_days = 7
  tags = {
    Project        = "takeover-lab"
    Name           = "worker"
    State          = "TakeoverLab"
    Struct8Creator = "Contato Struct"
  }
}
