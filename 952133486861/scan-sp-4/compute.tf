resource "aws_lambda_function" "BuscaVerbetes" {
  function_name                  = "BuscaVerbetes"
  architectures                  = ["arm64"]
  filename                       = "imported_lambda_placeholder.zip"
  handler                        = "BuscaVerbetes.lambda_handler"
  memory_size                    = 3008
  reserved_concurrent_executions = -1
  role                           = aws_iam_role.IAM_Role_aws_lambda_function_BuscaVerbetes.arn
  runtime                        = "python3.10"
  timeout                        = 5
  environment {
    variables = {
      Account                            = "952133486861"
      LambdaName                         = "BuscaVerbetes"
      Region                             = "sa-east-1"
      aws_dynamodb_table_Target_Name_0   = "DicionarioDB"
      aws_dynamodb_table_Target_Region_0 = "sa-east-1"
    }
  }
  ephemeral_storage {
    size = 512
  }
  lifecycle {
    ignore_changes = [filename, source_code_hash]
  }
  logging_config {
    log_format = "Text"
  }
  tags = {
    Name           = "BuscaVerbetes"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
  depends_on = [aws_iam_role_policy_attachment.IAM_Policy_BuscaVerbetes_State_ProcessingDev_attach_IAM_Role_aws_lambda_function_BuscaVerbetes]
}

resource "aws_lambda_function" "CognitoAuthorizer" {
  function_name                  = "CognitoAuthorizer"
  architectures                  = ["arm64"]
  filename                       = "imported_lambda_placeholder.zip"
  handler                        = "CognitoAuthorizer.lambda_handler"
  memory_size                    = 1500
  reserved_concurrent_executions = -1
  role                           = aws_iam_role.IAM_Role_aws_lambda_function_CognitoAuthorizer.arn
  runtime                        = "python3.10"
  timeout                        = 2
  environment {
    variables = {
      Account                           = "952133486861"
      LambdaName                        = "CognitoAuthorizer"
      Region                            = "sa-east-1"
      aws_ssm_parameter_Source_ARN_0    = "arn:aws:ssm:sa-east-1:952133486861:parameter/ParameterSSM_CogClientDicionario"
      aws_ssm_parameter_Source_Name_0   = "ParameterSSM_CogClientDicionario"
      aws_ssm_parameter_Source_Region_0 = "sa-east-1"
    }
  }
  ephemeral_storage {
    size = 512
  }
  lifecycle {
    ignore_changes = [filename, source_code_hash]
  }
  logging_config {
    log_format = "Text"
  }
  tags = {
    Name           = "CognitoAuthorizer"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
  depends_on = [aws_iam_role_policy_attachment.IAM_Policy_CognitoAuthorizer_State_ProcessingDev_attach_IAM_Role_aws_lambda_function_CognitoAuthorizer]
}

resource "aws_lambda_function" "InterfaceAdm" {
  function_name                  = "InterfaceAdm"
  architectures                  = ["arm64"]
  filename                       = "imported_lambda_placeholder.zip"
  handler                        = "InterfaceAdm.lambda_handler"
  memory_size                    = 3008
  reserved_concurrent_executions = -1
  role                           = aws_iam_role.IAM_Role_aws_lambda_function_InterfaceAdm.arn
  runtime                        = "python3.10"
  timeout                        = 300
  environment {
    variables = {
      Account                            = "952133486861"
      LambdaName                         = "InterfaceAdm"
      Region                             = "sa-east-1"
      aws_dynamodb_table_Target_Name_0   = "DicionarioDB"
      aws_dynamodb_table_Target_Region_0 = "sa-east-1"
      aws_sns_topic_Target_Name_0        = "Topic"
      aws_sns_topic_Target_Region_0      = "sa-east-1"
    }
  }
  ephemeral_storage {
    size = 512
  }
  lifecycle {
    ignore_changes = [filename, source_code_hash]
  }
  logging_config {
    log_format = "Text"
  }
  tags = {
    Name           = "InterfaceAdm"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
  depends_on = [aws_iam_role_policy_attachment.IAM_Policy_InterfaceAdm_State_ProcessingDev_attach_IAM_Role_aws_lambda_function_InterfaceAdm]
}

resource "aws_lambda_function" "conversor-pdf-to-text" {
  function_name                  = "conversor-pdf-to-text"
  architectures                  = ["x86_64"]
  filename                       = "imported_lambda_placeholder.zip"
  handler                        = "conversor-pdf-to-text.lambda_handler"
  layers                         = ["arn:aws:lambda:sa-east-1:952133486861:layer:pdfplumber-layer:13"]
  memory_size                    = 3008
  reserved_concurrent_executions = -1
  role                           = aws_iam_role.IAM_Role_aws_lambda_function_conversor-pdf-to-text.arn
  runtime                        = "python3.10"
  timeout                        = 5
  environment {
    variables = {
      Account                            = "952133486861"
      LambdaName                         = "conversor-pdf-to-text"
      Region                             = "sa-east-1"
      aws_dynamodb_table_Target_Name_0   = "DicionarioDB"
      aws_dynamodb_table_Target_Region_0 = "sa-east-1"
      aws_s3_bucket_Target_Name_0        = "dicionario-consterapia-dev"
      aws_s3_bucket_Target_Region_0      = "sa-east-1"
    }
  }
  ephemeral_storage {
    size = 512
  }
  lifecycle {
    ignore_changes = [filename, source_code_hash]
  }
  logging_config {
    log_format = "Text"
  }
  tags = {
    Name           = "conversor-pdf-to-text"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
  depends_on = [aws_iam_role_policy_attachment.IAM_Policy_conversor-pdf-to-text_State_ProcessingDev_attach_IAM_Role_aws_lambda_function_conversor-pdf-to-text]
}

resource "aws_lambda_function" "verifica-canal-farmacopeia" {
  function_name                  = "verifica-canal-farmacopeia"
  architectures                  = ["x86_64"]
  filename                       = "imported_lambda_placeholder.zip"
  handler                        = "InterfaceAdm.lambda_handler"
  memory_size                    = 128
  reserved_concurrent_executions = -1
  role                           = aws_iam_role.IAM_Role_aws_lambda_function_verifica-canal-farmacopeia.arn
  runtime                        = "python3.9"
  timeout                        = 10
  environment {
    variables = {
      Account                            = "952133486861"
      LambdaName                         = "verifica-canal-farmacopeia"
      Region                             = "sa-east-1"
      aws_dynamodb_table_Target_Name_0   = "DicionarioDB"
      aws_dynamodb_table_Target_Region_0 = "sa-east-1"
      aws_sns_topic_Target_Name_0        = "Topic"
      aws_sns_topic_Target_Region_0      = "sa-east-1"
    }
  }
  ephemeral_storage {
    size = 512
  }
  lifecycle {
    ignore_changes = [filename, source_code_hash]
  }
  logging_config {
    log_format = "Text"
  }
  tags = {
    Name           = "verifica-canal-farmacopeia"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
  depends_on = [aws_iam_role_policy_attachment.IAM_Policy_verifica-canal-farmacopeia_State_ProcessingDev_attach_IAM_Role_aws_lambda_function_verifica-canal-farmacopeia]
}

resource "aws_lambda_permission" "perm_aws_api_gateway_rest_api_Dicionario_to_BuscaVerbetes_BuscaVerbetes_POST" {
  function_name = aws_lambda_function.BuscaVerbetes.function_name
  statement_id  = "Lambda_Permission_APIG_Integration_Request_Dicionario_To_BuscaVerbetes_Method_POST"
  principal     = "apigateway.amazonaws.com"
  action        = "lambda:InvokeFunction"
  source_arn    = "${aws_api_gateway_rest_api.Dicionario.execution_arn}/*/POST${aws_api_gateway_resource.BuscaVerbetes.path}"
}

resource "aws_lambda_permission" "perm_aws_api_gateway_rest_api_Dicionario_to_CognitoAuthorizer_CognitoAuthorizer_POST" {
  function_name = aws_lambda_function.CognitoAuthorizer.function_name
  statement_id  = "Lambda_Permission_APIG_Integration_Request_Dicionario_To_CognitoAuthorizer_Method_POST"
  principal     = "apigateway.amazonaws.com"
  action        = "lambda:InvokeFunction"
  source_arn    = "${aws_api_gateway_rest_api.Dicionario.execution_arn}/*/POST${aws_api_gateway_resource.CognitoAuthorizer.path}"
}

resource "aws_lambda_permission" "perm_aws_api_gateway_rest_api_Dicionario_to_InterfaceAdm_InterfaceAdm_POST" {
  function_name = aws_lambda_function.InterfaceAdm.function_name
  statement_id  = "Lambda_Permission_APIG_Integration_Request_Dicionario_To_InterfaceAdm_Method_POST"
  principal     = "apigateway.amazonaws.com"
  action        = "lambda:InvokeFunction"
  source_arn    = "${aws_api_gateway_rest_api.Dicionario.execution_arn}/*/POST${aws_api_gateway_resource.InterfaceAdm.path}"
}

resource "aws_lambda_permission" "perm_aws_api_gateway_rest_api_Dicionario_to_conversor-pdf-to-text_conversor-pdf-to-text_POST" {
  function_name = aws_lambda_function.conversor-pdf-to-text.function_name
  statement_id  = "Lambda_Permission_APIG_Integration_Request_Dicionario_To_conversor-pdf-to-text_Method_POST"
  principal     = "apigateway.amazonaws.com"
  action        = "lambda:InvokeFunction"
  source_arn    = "${aws_api_gateway_rest_api.Dicionario.execution_arn}/*/POST${aws_api_gateway_resource.conversor-pdf-to-text.path}"
}

resource "aws_lambda_permission" "perm_aws_api_gateway_rest_api_Dicionario_to_verifica-canal-farmacopeia_verifica-canal-farmacopeia_POST" {
  function_name = aws_lambda_function.verifica-canal-farmacopeia.function_name
  statement_id  = "Lambda_Permission_APIG_Integration_Request_Dicionario_To_verifica-canal-farmacopeia_Method_POST"
  principal     = "apigateway.amazonaws.com"
  action        = "lambda:InvokeFunction"
  source_arn    = "${aws_api_gateway_rest_api.Dicionario.execution_arn}/*/POST${aws_api_gateway_resource.verifica-canal-farmacopeia.path}"
}

resource "aws_appautoscaling_policy" "sc_policy_Read_DicionarioDB" {
  name               = "AppAutoScallingPolicy_To_DicionarioDB_RCU"
  resource_id        = aws_appautoscaling_target.sc_target_Read_DicionarioDB.resource_id
  policy_type        = "TargetTrackingScaling"
  scalable_dimension = aws_appautoscaling_target.sc_target_Read_DicionarioDB.scalable_dimension
  service_namespace  = aws_appautoscaling_target.sc_target_Read_DicionarioDB.service_namespace
  target_tracking_scaling_policy_configuration {
    target_value = 20.0
    predefined_metric_specification {
      predefined_metric_type = "DynamoDBReadCapacityUtilization"
    }
  }
}

resource "aws_appautoscaling_policy" "sc_policy_Write_DicionarioDB" {
  name               = "AppAutoScallingPolicy_To_DicionarioDB_WCU"
  resource_id        = aws_appautoscaling_target.sc_target_Write_DicionarioDB.resource_id
  policy_type        = "TargetTrackingScaling"
  scalable_dimension = aws_appautoscaling_target.sc_target_Write_DicionarioDB.scalable_dimension
  service_namespace  = aws_appautoscaling_target.sc_target_Write_DicionarioDB.service_namespace
  target_tracking_scaling_policy_configuration {
    target_value = 20.0
    predefined_metric_specification {
      predefined_metric_type = "DynamoDBWriteCapacityUtilization"
    }
  }
}

resource "aws_appautoscaling_target" "sc_target_Read_DicionarioDB" {
  resource_id        = "table/${aws_dynamodb_table.DicionarioDB.name}"
  max_capacity       = 25
  min_capacity       = 5
  scalable_dimension = "dynamodb:table:ReadCapacityUnits"
  service_namespace  = "dynamodb"
  tags = {
    Name           = "sc_target_Read_DicionarioDB"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_appautoscaling_target" "sc_target_Write_DicionarioDB" {
  resource_id        = "table/${aws_dynamodb_table.DicionarioDB.name}"
  max_capacity       = 25
  min_capacity       = 5
  scalable_dimension = "dynamodb:table:WriteCapacityUnits"
  service_namespace  = "dynamodb"
  tags = {
    Name           = "sc_target_Write_DicionarioDB"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}
