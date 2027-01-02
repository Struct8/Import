resource "aws_cloudwatch_log_group" "CloudWatchLogGroup_From_Lambda_BuscaVerbetes" {
  name              = "/aws/lambda/BuscaVerbetes"
  log_group_class   = "STANDARD"
  retention_in_days = 1
  tags = {
    Name           = "CloudWatchLogGroup_From_Lambda_BuscaVerbetes"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_cloudwatch_log_group" "CloudWatchLogGroup_From_Lambda_CognitoAuthorizer" {
  name              = "/aws/lambda/CognitoAuthorizer"
  log_group_class   = "STANDARD"
  retention_in_days = 1
  tags = {
    Name           = "CloudWatchLogGroup_From_Lambda_CognitoAuthorizer"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_cloudwatch_log_group" "CloudWatchLogGroup_From_Lambda_InterfaceAdm" {
  name              = "/aws/lambda/InterfaceAdm"
  log_group_class   = "STANDARD"
  retention_in_days = 1
  tags = {
    Name           = "CloudWatchLogGroup_From_Lambda_InterfaceAdm"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_cloudwatch_log_group" "CloudWatchLogGroup_From_Lambda_conversor-pdf-to-text" {
  name              = "/aws/lambda/conversor-pdf-to-text"
  log_group_class   = "STANDARD"
  retention_in_days = 1
  tags = {
    Name           = "CloudWatchLogGroup_From_Lambda_conversor-pdf-to-text"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_cloudwatch_log_group" "CloudWatchLogGroup_From_Lambda_verifica-canal-farmacopeia" {
  name              = "/aws/lambda/verifica-canal-farmacopeia"
  log_group_class   = "STANDARD"
  retention_in_days = 1
  tags = {
    Name           = "CloudWatchLogGroup_From_Lambda_verifica-canal-farmacopeia"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}
