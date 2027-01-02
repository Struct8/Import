resource "aws_api_gateway_deployment" "r_8t4p5e_e9oss7par1" {
  rest_api_id = aws_api_gateway_rest_api.Dicionario.id
  description = "APIGateway deployment Dicionario created by CloudMan."
  lifecycle {
    create_before_destroy = true
  }
  depends_on = [aws_api_gateway_resource.BuscaVerbetes, aws_api_gateway_resource.CognitoAuthorizer, aws_api_gateway_resource.InterfaceAdm, aws_api_gateway_resource.conversor-pdf-to-text, aws_api_gateway_resource.verifica-canal-farmacopeia, aws_api_gateway_method.BuscaVerbetes_OPTIONS, aws_api_gateway_method.BuscaVerbetes_POST, aws_api_gateway_method.CognitoAuthorizer_OPTIONS, aws_api_gateway_method.CognitoAuthorizer_POST, aws_api_gateway_method.InterfaceAdm_OPTIONS, aws_api_gateway_method.InterfaceAdm_POST, aws_api_gateway_method.conversor-pdf-to-text_OPTIONS, aws_api_gateway_method.conversor-pdf-to-text_POST, aws_api_gateway_method.verifica-canal-farmacopeia_OPTIONS, aws_api_gateway_method.verifica-canal-farmacopeia_POST, aws_api_gateway_method_response.BuscaVerbetes_OPTIONS_200, aws_api_gateway_integration.BuscaVerbetes_POST, aws_api_gateway_method_response.BuscaVerbetes_POST_200, aws_api_gateway_integration_response.BuscaVerbetes_POST_200, aws_api_gateway_method_response.CognitoAuthorizer_OPTIONS_200, aws_api_gateway_integration.CognitoAuthorizer_POST, aws_api_gateway_method_response.CognitoAuthorizer_POST_200, aws_api_gateway_integration_response.CognitoAuthorizer_POST_200, aws_api_gateway_method_response.InterfaceAdm_OPTIONS_200, aws_api_gateway_integration.InterfaceAdm_POST, aws_api_gateway_method_response.InterfaceAdm_POST_200, aws_api_gateway_integration_response.InterfaceAdm_POST_200, aws_api_gateway_method_response.conversor-pdf-to-text_OPTIONS_200, aws_api_gateway_integration.conversor-pdf-to-text_POST, aws_api_gateway_method_response.conversor-pdf-to-text_POST_200, aws_api_gateway_integration_response.conversor-pdf-to-text_POST_200, aws_api_gateway_method_response.verifica-canal-farmacopeia_OPTIONS_200, aws_api_gateway_integration.verifica-canal-farmacopeia_POST, aws_api_gateway_method_response.verifica-canal-farmacopeia_POST_200, aws_api_gateway_integration_response.verifica-canal-farmacopeia_POST_200]
}

resource "aws_api_gateway_integration" "BuscaVerbetes_POST" {
  resource_id             = aws_api_gateway_resource.BuscaVerbetes.id
  rest_api_id             = aws_api_gateway_rest_api.Dicionario.id
  cache_namespace         = "mx4yf2"
  http_method             = aws_api_gateway_method.BuscaVerbetes_POST.http_method
  integration_http_method = "POST"
  passthrough_behavior    = "WHEN_NO_MATCH"
  type                    = "AWS"
  uri                     = aws_lambda_function.BuscaVerbetes.invoke_arn
  tls_config {
    insecure_skip_verification = false
  }
  depends_on = [aws_lambda_permission.perm_aws_api_gateway_rest_api_Dicionario_to_BuscaVerbetes_BuscaVerbetes_POST]
}

resource "aws_api_gateway_integration" "CognitoAuthorizer_POST" {
  resource_id             = aws_api_gateway_resource.CognitoAuthorizer.id
  rest_api_id             = aws_api_gateway_rest_api.Dicionario.id
  cache_namespace         = "2aepba"
  http_method             = aws_api_gateway_method.CognitoAuthorizer_POST.http_method
  integration_http_method = "POST"
  passthrough_behavior    = "WHEN_NO_MATCH"
  type                    = "AWS"
  uri                     = aws_lambda_function.CognitoAuthorizer.invoke_arn
  tls_config {
    insecure_skip_verification = false
  }
  depends_on = [aws_lambda_permission.perm_aws_api_gateway_rest_api_Dicionario_to_CognitoAuthorizer_CognitoAuthorizer_POST]
}

resource "aws_api_gateway_integration" "InterfaceAdm_POST" {
  resource_id             = aws_api_gateway_resource.InterfaceAdm.id
  rest_api_id             = aws_api_gateway_rest_api.Dicionario.id
  cache_namespace         = "iqotdp"
  http_method             = aws_api_gateway_method.InterfaceAdm_POST.http_method
  integration_http_method = "POST"
  passthrough_behavior    = "WHEN_NO_MATCH"
  type                    = "AWS"
  uri                     = aws_lambda_function.InterfaceAdm.invoke_arn
  tls_config {
    insecure_skip_verification = false
  }
  depends_on = [aws_lambda_permission.perm_aws_api_gateway_rest_api_Dicionario_to_InterfaceAdm_InterfaceAdm_POST]
}

resource "aws_api_gateway_integration" "conversor-pdf-to-text_POST" {
  resource_id             = aws_api_gateway_resource.conversor-pdf-to-text.id
  rest_api_id             = aws_api_gateway_rest_api.Dicionario.id
  cache_namespace         = "nkf1dj"
  http_method             = aws_api_gateway_method.conversor-pdf-to-text_POST.http_method
  integration_http_method = "POST"
  passthrough_behavior    = "WHEN_NO_MATCH"
  type                    = "AWS"
  uri                     = aws_lambda_function.conversor-pdf-to-text.invoke_arn
  tls_config {
    insecure_skip_verification = false
  }
  depends_on = [aws_lambda_permission.perm_aws_api_gateway_rest_api_Dicionario_to_conversor-pdf-to-text_conversor-pdf-to-text_POST]
}

resource "aws_api_gateway_integration" "verifica-canal-farmacopeia_POST" {
  resource_id             = aws_api_gateway_resource.verifica-canal-farmacopeia.id
  rest_api_id             = aws_api_gateway_rest_api.Dicionario.id
  cache_namespace         = "jgnki8"
  http_method             = aws_api_gateway_method.verifica-canal-farmacopeia_POST.http_method
  integration_http_method = "POST"
  passthrough_behavior    = "WHEN_NO_MATCH"
  type                    = "AWS"
  uri                     = aws_lambda_function.verifica-canal-farmacopeia.invoke_arn
  tls_config {
    insecure_skip_verification = false
  }
  depends_on = [aws_lambda_permission.perm_aws_api_gateway_rest_api_Dicionario_to_verifica-canal-farmacopeia_verifica-canal-farmacopeia_POST]
}

resource "aws_api_gateway_integration_response" "BuscaVerbetes_POST_200" {
  resource_id      = aws_api_gateway_resource.BuscaVerbetes.id
  rest_api_id      = aws_api_gateway_rest_api.Dicionario.id
  content_handling = "CONVERT_TO_TEXT"
  http_method      = aws_api_gateway_method.BuscaVerbetes_POST.http_method
  status_code      = "200"
  depends_on       = [aws_api_gateway_integration.BuscaVerbetes_POST, aws_api_gateway_method_response.BuscaVerbetes_POST_200]
}

resource "aws_api_gateway_integration_response" "CognitoAuthorizer_POST_200" {
  resource_id      = aws_api_gateway_resource.CognitoAuthorizer.id
  rest_api_id      = aws_api_gateway_rest_api.Dicionario.id
  content_handling = "CONVERT_TO_TEXT"
  http_method      = aws_api_gateway_method.CognitoAuthorizer_POST.http_method
  status_code      = "200"
  depends_on       = [aws_api_gateway_integration.CognitoAuthorizer_POST, aws_api_gateway_method_response.CognitoAuthorizer_POST_200]
}

resource "aws_api_gateway_integration_response" "InterfaceAdm_POST_200" {
  resource_id      = aws_api_gateway_resource.InterfaceAdm.id
  rest_api_id      = aws_api_gateway_rest_api.Dicionario.id
  content_handling = "CONVERT_TO_TEXT"
  http_method      = aws_api_gateway_method.InterfaceAdm_POST.http_method
  status_code      = "200"
  depends_on       = [aws_api_gateway_integration.InterfaceAdm_POST, aws_api_gateway_method_response.InterfaceAdm_POST_200]
}

resource "aws_api_gateway_integration_response" "conversor-pdf-to-text_POST_200" {
  resource_id      = aws_api_gateway_resource.conversor-pdf-to-text.id
  rest_api_id      = aws_api_gateway_rest_api.Dicionario.id
  content_handling = "CONVERT_TO_TEXT"
  http_method      = aws_api_gateway_method.conversor-pdf-to-text_POST.http_method
  status_code      = "200"
  depends_on       = [aws_api_gateway_integration.conversor-pdf-to-text_POST, aws_api_gateway_method_response.conversor-pdf-to-text_POST_200]
}

resource "aws_api_gateway_integration_response" "verifica-canal-farmacopeia_POST_200" {
  resource_id      = aws_api_gateway_resource.verifica-canal-farmacopeia.id
  rest_api_id      = aws_api_gateway_rest_api.Dicionario.id
  content_handling = "CONVERT_TO_TEXT"
  http_method      = aws_api_gateway_method.verifica-canal-farmacopeia_POST.http_method
  status_code      = "200"
  depends_on       = [aws_api_gateway_integration.verifica-canal-farmacopeia_POST, aws_api_gateway_method_response.verifica-canal-farmacopeia_POST_200]
}

resource "aws_api_gateway_method" "BuscaVerbetes_OPTIONS" {
  resource_id   = aws_api_gateway_resource.BuscaVerbetes.id
  rest_api_id   = aws_api_gateway_rest_api.Dicionario.id
  authorization = "NONE"
  http_method   = "OPTIONS"
}

resource "aws_api_gateway_method" "BuscaVerbetes_POST" {
  resource_id   = aws_api_gateway_resource.BuscaVerbetes.id
  rest_api_id   = aws_api_gateway_rest_api.Dicionario.id
  authorization = "NONE"
  http_method   = "POST"
}

resource "aws_api_gateway_method" "CognitoAuthorizer_OPTIONS" {
  resource_id   = aws_api_gateway_resource.CognitoAuthorizer.id
  rest_api_id   = aws_api_gateway_rest_api.Dicionario.id
  authorization = "NONE"
  http_method   = "OPTIONS"
}

resource "aws_api_gateway_method" "CognitoAuthorizer_POST" {
  resource_id   = aws_api_gateway_resource.CognitoAuthorizer.id
  rest_api_id   = aws_api_gateway_rest_api.Dicionario.id
  authorization = "NONE"
  http_method   = "POST"
}

resource "aws_api_gateway_method" "InterfaceAdm_OPTIONS" {
  resource_id   = aws_api_gateway_resource.InterfaceAdm.id
  rest_api_id   = aws_api_gateway_rest_api.Dicionario.id
  authorization = "NONE"
  http_method   = "OPTIONS"
}

resource "aws_api_gateway_method" "InterfaceAdm_POST" {
  resource_id   = aws_api_gateway_resource.InterfaceAdm.id
  rest_api_id   = aws_api_gateway_rest_api.Dicionario.id
  authorization = "NONE"
  http_method   = "POST"
}

resource "aws_api_gateway_method" "conversor-pdf-to-text_OPTIONS" {
  resource_id   = aws_api_gateway_resource.conversor-pdf-to-text.id
  rest_api_id   = aws_api_gateway_rest_api.Dicionario.id
  authorization = "NONE"
  http_method   = "OPTIONS"
}

resource "aws_api_gateway_method" "conversor-pdf-to-text_POST" {
  resource_id   = aws_api_gateway_resource.conversor-pdf-to-text.id
  rest_api_id   = aws_api_gateway_rest_api.Dicionario.id
  authorization = "NONE"
  http_method   = "POST"
}

resource "aws_api_gateway_method" "verifica-canal-farmacopeia_OPTIONS" {
  resource_id   = aws_api_gateway_resource.verifica-canal-farmacopeia.id
  rest_api_id   = aws_api_gateway_rest_api.Dicionario.id
  authorization = "NONE"
  http_method   = "OPTIONS"
}

resource "aws_api_gateway_method" "verifica-canal-farmacopeia_POST" {
  resource_id   = aws_api_gateway_resource.verifica-canal-farmacopeia.id
  rest_api_id   = aws_api_gateway_rest_api.Dicionario.id
  authorization = "NONE"
  http_method   = "POST"
}

resource "aws_api_gateway_method_response" "BuscaVerbetes_OPTIONS_200" {
  resource_id = aws_api_gateway_resource.BuscaVerbetes.id
  rest_api_id = aws_api_gateway_rest_api.Dicionario.id
  http_method = aws_api_gateway_method.BuscaVerbetes_OPTIONS.http_method
  status_code = "200"
  response_models = {
    "application/json" = "Empty"
  }
  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_method_response" "BuscaVerbetes_POST_200" {
  resource_id = aws_api_gateway_resource.BuscaVerbetes.id
  rest_api_id = aws_api_gateway_rest_api.Dicionario.id
  http_method = aws_api_gateway_method.BuscaVerbetes_POST.http_method
  status_code = "200"
  response_models = {
    "application/json" = "Empty"
  }
  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_method_response" "CognitoAuthorizer_OPTIONS_200" {
  resource_id = aws_api_gateway_resource.CognitoAuthorizer.id
  rest_api_id = aws_api_gateway_rest_api.Dicionario.id
  http_method = aws_api_gateway_method.CognitoAuthorizer_OPTIONS.http_method
  status_code = "200"
  response_models = {
    "application/json" = "Empty"
  }
  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_method_response" "CognitoAuthorizer_POST_200" {
  resource_id = aws_api_gateway_resource.CognitoAuthorizer.id
  rest_api_id = aws_api_gateway_rest_api.Dicionario.id
  http_method = aws_api_gateway_method.CognitoAuthorizer_POST.http_method
  status_code = "200"
  response_models = {
    "application/json" = "Empty"
  }
  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_method_response" "InterfaceAdm_OPTIONS_200" {
  resource_id = aws_api_gateway_resource.InterfaceAdm.id
  rest_api_id = aws_api_gateway_rest_api.Dicionario.id
  http_method = aws_api_gateway_method.InterfaceAdm_OPTIONS.http_method
  status_code = "200"
  response_models = {
    "application/json" = "Empty"
  }
  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_method_response" "InterfaceAdm_POST_200" {
  resource_id = aws_api_gateway_resource.InterfaceAdm.id
  rest_api_id = aws_api_gateway_rest_api.Dicionario.id
  http_method = aws_api_gateway_method.InterfaceAdm_POST.http_method
  status_code = "200"
  response_models = {
    "application/json" = "Empty"
  }
  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_method_response" "conversor-pdf-to-text_OPTIONS_200" {
  resource_id = aws_api_gateway_resource.conversor-pdf-to-text.id
  rest_api_id = aws_api_gateway_rest_api.Dicionario.id
  http_method = aws_api_gateway_method.conversor-pdf-to-text_OPTIONS.http_method
  status_code = "200"
  response_models = {
    "application/json" = "Empty"
  }
  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_method_response" "conversor-pdf-to-text_POST_200" {
  resource_id = aws_api_gateway_resource.conversor-pdf-to-text.id
  rest_api_id = aws_api_gateway_rest_api.Dicionario.id
  http_method = aws_api_gateway_method.conversor-pdf-to-text_POST.http_method
  status_code = "200"
  response_models = {
    "application/json" = "Empty"
  }
  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_method_response" "verifica-canal-farmacopeia_OPTIONS_200" {
  resource_id = aws_api_gateway_resource.verifica-canal-farmacopeia.id
  rest_api_id = aws_api_gateway_rest_api.Dicionario.id
  http_method = aws_api_gateway_method.verifica-canal-farmacopeia_OPTIONS.http_method
  status_code = "200"
  response_models = {
    "application/json" = "Empty"
  }
  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_method_response" "verifica-canal-farmacopeia_POST_200" {
  resource_id = aws_api_gateway_resource.verifica-canal-farmacopeia.id
  rest_api_id = aws_api_gateway_rest_api.Dicionario.id
  http_method = aws_api_gateway_method.verifica-canal-farmacopeia_POST.http_method
  status_code = "200"
  response_models = {
    "application/json" = "Empty"
  }
  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_model" "Empty" {
  name         = "Empty"
  rest_api_id  = aws_api_gateway_rest_api.Dicionario.id
  content_type = "application/json"
  description  = "This is a default empty schema model"
  schema = <<EOF
{
  "$schema": "http://json-schema.org/draft-04/schema#",
  "title" : "Empty Schema",
  "type" : "object"
}
  EOF
}

resource "aws_api_gateway_model" "Error" {
  name         = "Error"
  rest_api_id  = aws_api_gateway_rest_api.Dicionario.id
  content_type = "application/json"
  description  = "This is a default error schema model"
  schema = <<EOF
{
  "$schema" : "http://json-schema.org/draft-04/schema#",
  "title" : "Error Schema",
  "type" : "object",
  "properties" : {
    "message" : { "type" : "string" }
  }
}
  EOF
}

resource "aws_api_gateway_resource" "BuscaVerbetes" {
  parent_id   = aws_api_gateway_rest_api.Dicionario.root_resource_id
  rest_api_id = aws_api_gateway_rest_api.Dicionario.id
  path_part   = "BuscaVerbetes"
}

resource "aws_api_gateway_resource" "CognitoAuthorizer" {
  parent_id   = aws_api_gateway_rest_api.Dicionario.root_resource_id
  rest_api_id = aws_api_gateway_rest_api.Dicionario.id
  path_part   = "CognitoAuthorizer"
}

resource "aws_api_gateway_resource" "InterfaceAdm" {
  parent_id   = aws_api_gateway_rest_api.Dicionario.root_resource_id
  rest_api_id = aws_api_gateway_rest_api.Dicionario.id
  path_part   = "InterfaceAdm"
}

resource "aws_api_gateway_resource" "conversor-pdf-to-text" {
  parent_id   = aws_api_gateway_rest_api.Dicionario.root_resource_id
  rest_api_id = aws_api_gateway_rest_api.Dicionario.id
  path_part   = "conversor-pdf-to-text"
}

resource "aws_api_gateway_resource" "verifica-canal-farmacopeia" {
  parent_id   = aws_api_gateway_rest_api.Dicionario.root_resource_id
  rest_api_id = aws_api_gateway_rest_api.Dicionario.id
  path_part   = "verifica-canal-farmacopeia"
}

resource "aws_api_gateway_rest_api" "Dicionario" {
  name = "Dicionario"
  endpoint_configuration {
    types = ["REGIONAL"]
  }
  tags = {
    Name           = "Dicionario"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_api_gateway_stage" "Dicionario" {
  deployment_id = aws_api_gateway_deployment.r_8t4p5e_e9oss7par1.id
  rest_api_id   = aws_api_gateway_rest_api.Dicionario.id
  stage_name    = "Dev"
  tags = {
    Name           = "Dicionario"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
  variables = {
    alias = "Dev"
  }
}

resource "aws_api_gateway_usage_plan" "DiconarioLimits" {
  name = "DiconarioLimits_Stage_Dev"
  api_stages {
    api_id = aws_api_gateway_stage.Dicionario.rest_api_id
    stage  = aws_api_gateway_stage.Dicionario.stage_name
  }
  quota_settings {
    limit  = 1000
    period = "DAY"
  }
  tags = {
    Name           = "DiconarioLimits"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
  throttle_settings {
    burst_limit = 10
    rate_limit  = 3
  }
}

resource "aws_cloudfront_distribution" "CFDistribution1" {
  aliases             = ["dicionario.cloudman.pro"]
  comment             = "CFDistribution1"
  default_root_object = "index.html"
  enabled             = true
  http_version        = "http2"
  price_class         = "PriceClass_All"
  wait_for_deployment = true
  default_cache_behavior {
    cache_policy_id        = "658327ea-f89d-4fab-a63d-7e88639e58f6"
    target_origin_id       = "S3-origin_dicionario-consterapia-dev"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    default_ttl            = 0
    max_ttl                = 0
    min_ttl                = 0
    smooth_streaming       = false
    viewer_protocol_policy = "redirect-to-https"
    grpc_config {
      enabled = false
    }
  }
  ordered_cache_behavior {
    cache_policy_id        = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad"
    target_origin_id       = "api-gateway-origin_Dicionario_/Dev"
    allowed_methods        = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    default_ttl            = 0
    max_ttl                = 0
    min_ttl                = 0
    path_pattern           = "/Dev/*"
    smooth_streaming       = false
    viewer_protocol_policy = "redirect-to-https"
    grpc_config {
      enabled = false
    }
  }
  origin {
    domain_name                 = "${aws_api_gateway_rest_api.Dicionario.id}.execute-api.${data.aws_region.current.region}.amazonaws.com"
    origin_id                   = "api-gateway-origin_Dicionario_/Dev"
    response_completion_timeout = 0
    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "https-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
    origin_shield {
      enabled              = true
      origin_shield_region = "sa-east-1"
    }
  }
  origin {
    domain_name                 = aws_s3_bucket.dicionario-consterapia-dev.bucket_regional_domain_name
    origin_id                   = "S3-origin_dicionario-consterapia-dev"
    response_completion_timeout = 0
    origin_shield {
      enabled              = true
      origin_shield_region = "sa-east-1"
    }
    s3_origin_config {
      origin_access_identity = aws_cloudfront_origin_access_identity.E3HM85MICY6C8M.cloudfront_access_identity_path
    }
  }
  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }
  tags = {
    Name           = "CFDistribution1"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
  viewer_certificate {
    acm_certificate_arn      = "arn:aws:acm:us-east-1:952133486861:certificate/c1fd6c73-8733-4939-b837-7133d2142f1b"
    minimum_protocol_version = "TLSv1"
    ssl_support_method       = "sni-only"
  }
}

resource "aws_cloudfront_origin_access_identity" "E3HM85MICY6C8M" {
  comment = "Origin_Access_Identity_CFDistribution1"
}
