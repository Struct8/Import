resource "aws_sns_topic" "Topic_2" {
  name = "Topic"
  tags = {
    Name           = "Topic"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_sns_topic_subscription" "f1781c11-5099-4357-be21-aa6c3119c250" {
  endpoint  = "rbpmconsulting@gmail.com"
  protocol  = "email"
  topic_arn = aws_sns_topic.Topic_2.arn
}
