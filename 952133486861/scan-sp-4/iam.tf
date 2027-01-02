resource "aws_iam_policy" "IAM_Policy_BuscaVerbetes_State_ProcessingDev" {
  name        = "IAM_Policy_BuscaVerbetes_State_ProcessingDev"
  description = "Created by CloudMan"
  policy = jsonencode({
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": [
        "${aws_cloudwatch_log_group.CloudWatchLogGroup_From_Lambda_BuscaVerbetes.arn}:*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "dynamodb:BatchGetItem",
        "dynamodb:BatchWriteItem",
        "dynamodb:ConditionCheckItem",
        "dynamodb:DeleteItem",
        "dynamodb:GetItem",
        "dynamodb:GetRecords",
        "dynamodb:ListTables",
        "dynamodb:PutItem",
        "dynamodb:Query",
        "dynamodb:Scan",
        "dynamodb:UpdateItem"
      ],
      "Resource": [
        "${aws_dynamodb_table.DicionarioDB.arn}",
        "${aws_dynamodb_table.DicionarioDB.arn}/*"
      ]
    }
  ]
})
  tags = {
    Name           = "IAM_Policy_BuscaVerbetes_State_ProcessingDev"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_policy" "IAM_Policy_CogUPoolOIC_State_CognitoIOC" {
  name        = "IAM_Policy_CogUPoolOIC_State_CognitoIOC"
  description = "Created by CloudMan"
  policy = <<EOF
{
  "Statement": [
    {
      "Action": "sns:Publish",
      "Effect": "Allow",
      "Resource": "*"
    }
  ],
  "Version": "2012-10-17"
}
  EOF
  tags = {
    Name           = "IAM_Policy_CogUPoolOIC_State_CognitoIOC"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_policy" "IAM_Policy_CognitoAuthorizer_State_ProcessingDev" {
  name        = "IAM_Policy_CognitoAuthorizer_State_ProcessingDev"
  description = "Created by CloudMan"
  policy = jsonencode({
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": [
        "${aws_cloudwatch_log_group.CloudWatchLogGroup_From_Lambda_CognitoAuthorizer.arn}:*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "ssm:GetParameter"
      ],
      "Resource": [
        "${aws_ssm_parameter.CogClientDicionario.arn}"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "ssm:GetParameter"
      ],
      "Resource": [
        "${aws_ssm_parameter.CogUPoolOIC.arn}"
      ]
    }
  ]
})
  tags = {
    Name           = "IAM_Policy_CognitoAuthorizer_State_ProcessingDev"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_policy" "IAM_Policy_InterfaceAdm_State_ProcessingDev" {
  name        = "IAM_Policy_InterfaceAdm_State_ProcessingDev"
  description = "Created by CloudMan"
  policy = jsonencode({
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": [
        "${aws_cloudwatch_log_group.CloudWatchLogGroup_From_Lambda_InterfaceAdm.arn}:*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "dynamodb:BatchGetItem",
        "dynamodb:BatchWriteItem",
        "dynamodb:ConditionCheckItem",
        "dynamodb:DeleteItem",
        "dynamodb:GetItem",
        "dynamodb:GetRecords",
        "dynamodb:ListTables",
        "dynamodb:PutItem",
        "dynamodb:Query",
        "dynamodb:Scan",
        "dynamodb:UpdateItem"
      ],
      "Resource": [
        "${aws_dynamodb_table.DicionarioDB.arn}",
        "${aws_dynamodb_table.DicionarioDB.arn}/*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "sns:Publish"
      ],
      "Resource": [
        "${aws_sns_topic.Topic_2.arn}"
      ]
    }
  ]
})
  tags = {
    Name           = "IAM_Policy_InterfaceAdm_State_ProcessingDev"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_policy" "IAM_Policy_conversor-pdf-to-text_State_ProcessingDev" {
  name        = "IAM_Policy_conversor-pdf-to-text_State_ProcessingDev"
  description = "Created by CloudMan"
  policy = jsonencode({
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": [
        "${aws_cloudwatch_log_group.CloudWatchLogGroup_From_Lambda_conversor-pdf-to-text.arn}:*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "dynamodb:BatchGetItem",
        "dynamodb:BatchWriteItem",
        "dynamodb:ConditionCheckItem",
        "dynamodb:DeleteItem",
        "dynamodb:GetItem",
        "dynamodb:GetRecords",
        "dynamodb:ListTables",
        "dynamodb:PutItem",
        "dynamodb:Query",
        "dynamodb:Scan",
        "dynamodb:UpdateItem"
      ],
      "Resource": [
        "${aws_dynamodb_table.DicionarioDB.arn}",
        "${aws_dynamodb_table.DicionarioDB.arn}/*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "s3:*"
      ],
      "Resource": [
        "${aws_s3_bucket.dicionario-consterapia-dev.arn}",
        "${aws_s3_bucket.dicionario-consterapia-dev.arn}/*"
      ]
    }
  ]
})
  tags = {
    Name           = "IAM_Policy_conversor-pdf-to-text_State_ProcessingDev"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_policy" "IAM_Policy_verifica-canal-farmacopeia_State_ProcessingDev" {
  name        = "IAM_Policy_verifica-canal-farmacopeia_State_ProcessingDev"
  description = "Created by CloudMan"
  policy = jsonencode({
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": [
        "${aws_cloudwatch_log_group.CloudWatchLogGroup_From_Lambda_verifica-canal-farmacopeia.arn}:*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "dynamodb:BatchGetItem",
        "dynamodb:BatchWriteItem",
        "dynamodb:ConditionCheckItem",
        "dynamodb:DeleteItem",
        "dynamodb:GetItem",
        "dynamodb:GetRecords",
        "dynamodb:ListTables",
        "dynamodb:PutItem",
        "dynamodb:Query",
        "dynamodb:Scan",
        "dynamodb:UpdateItem"
      ],
      "Resource": [
        "${aws_dynamodb_table.DicionarioDB.arn}",
        "${aws_dynamodb_table.DicionarioDB.arn}/*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "sns:Publish"
      ],
      "Resource": [
        "${aws_sns_topic.Topic_2.arn}"
      ]
    }
  ]
})
  tags = {
    Name           = "IAM_Policy_verifica-canal-farmacopeia_State_ProcessingDev"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_role" "IAM_Role_aws_cognito_user_pool_CogUPoolOIC" {
  name                  = "IAM_Role_aws_cognito_user_pool_CogUPoolOIC"
  assume_role_policy    = "{\"Statement\":[{\"Action\":\"sts:AssumeRole\",\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"cognito-idp.amazonaws.com\"}}],\"Version\":\"2012-10-17\"}"
  force_detach_policies = false
  max_session_duration  = 3600
  path                  = "/"
  tags = {
    Name           = "IAM_Role_aws_cognito_user_pool_CogUPoolOIC"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_role" "IAM_Role_aws_lambda_function_BuscaVerbetes" {
  name                  = "IAM_Role_aws_lambda_function_BuscaVerbetes"
  assume_role_policy    = "{\"Statement\":[{\"Action\":\"sts:AssumeRole\",\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"lambda.amazonaws.com\"}}],\"Version\":\"2012-10-17\"}"
  force_detach_policies = false
  max_session_duration  = 3600
  path                  = "/"
  tags = {
    Name           = "IAM_Role_aws_lambda_function_BuscaVerbetes"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_role" "IAM_Role_aws_lambda_function_CognitoAuthorizer" {
  name                  = "IAM_Role_aws_lambda_function_CognitoAuthorizer"
  assume_role_policy    = "{\"Statement\":[{\"Action\":\"sts:AssumeRole\",\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"lambda.amazonaws.com\"}}],\"Version\":\"2012-10-17\"}"
  force_detach_policies = false
  max_session_duration  = 3600
  path                  = "/"
  tags = {
    Name           = "IAM_Role_aws_lambda_function_CognitoAuthorizer"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_role" "IAM_Role_aws_lambda_function_InterfaceAdm" {
  name                  = "IAM_Role_aws_lambda_function_InterfaceAdm"
  assume_role_policy    = "{\"Statement\":[{\"Action\":\"sts:AssumeRole\",\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"lambda.amazonaws.com\"}}],\"Version\":\"2012-10-17\"}"
  force_detach_policies = false
  max_session_duration  = 3600
  path                  = "/"
  tags = {
    Name           = "IAM_Role_aws_lambda_function_InterfaceAdm"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_role" "IAM_Role_aws_lambda_function_conversor-pdf-to-text" {
  name                  = "IAM_Role_aws_lambda_function_conversor-pdf-to-text"
  assume_role_policy    = "{\"Statement\":[{\"Action\":\"sts:AssumeRole\",\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"lambda.amazonaws.com\"}}],\"Version\":\"2012-10-17\"}"
  force_detach_policies = false
  max_session_duration  = 3600
  path                  = "/"
  tags = {
    Name           = "IAM_Role_aws_lambda_function_conversor-pdf-to-text"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_role" "IAM_Role_aws_lambda_function_verifica-canal-farmacopeia" {
  name                  = "IAM_Role_aws_lambda_function_verifica-canal-farmacopeia"
  assume_role_policy    = "{\"Statement\":[{\"Action\":\"sts:AssumeRole\",\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"lambda.amazonaws.com\"}}],\"Version\":\"2012-10-17\"}"
  force_detach_policies = false
  max_session_duration  = 3600
  path                  = "/"
  tags = {
    Name           = "IAM_Role_aws_lambda_function_verifica-canal-farmacopeia"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_role_policy_attachment" "IAM_Policy_BuscaVerbetes_State_ProcessingDev_attach_IAM_Role_aws_lambda_function_BuscaVerbetes" {
  policy_arn = aws_iam_policy.IAM_Policy_BuscaVerbetes_State_ProcessingDev.arn
  role       = aws_iam_role.IAM_Role_aws_lambda_function_BuscaVerbetes.name
}

resource "aws_iam_role_policy_attachment" "IAM_Policy_CogUPoolOIC_State_CognitoIOC_to_IAM_Role_aws_cognito_user_pool_CogUPoolOIC_attach" {
  policy_arn = aws_iam_policy.IAM_Policy_CogUPoolOIC_State_CognitoIOC.arn
  role       = aws_iam_role.IAM_Role_aws_cognito_user_pool_CogUPoolOIC.name
}

resource "aws_iam_role_policy_attachment" "IAM_Policy_CognitoAuthorizer_State_ProcessingDev_attach_IAM_Role_aws_lambda_function_CognitoAuthorizer" {
  policy_arn = aws_iam_policy.IAM_Policy_CognitoAuthorizer_State_ProcessingDev.arn
  role       = aws_iam_role.IAM_Role_aws_lambda_function_CognitoAuthorizer.name
}

resource "aws_iam_role_policy_attachment" "IAM_Policy_InterfaceAdm_State_ProcessingDev_attach_IAM_Role_aws_lambda_function_InterfaceAdm" {
  policy_arn = aws_iam_policy.IAM_Policy_InterfaceAdm_State_ProcessingDev.arn
  role       = aws_iam_role.IAM_Role_aws_lambda_function_InterfaceAdm.name
}

resource "aws_iam_role_policy_attachment" "IAM_Policy_conversor-pdf-to-text_State_ProcessingDev_attach_IAM_Role_aws_lambda_function_conversor-pdf-to-text" {
  policy_arn = aws_iam_policy.IAM_Policy_conversor-pdf-to-text_State_ProcessingDev.arn
  role       = aws_iam_role.IAM_Role_aws_lambda_function_conversor-pdf-to-text.name
}

resource "aws_iam_role_policy_attachment" "IAM_Policy_verifica-canal-farmacopeia_State_ProcessingDev_attach_IAM_Role_aws_lambda_function_verifica-canal-farmacopeia" {
  policy_arn = aws_iam_policy.IAM_Policy_verifica-canal-farmacopeia_State_ProcessingDev.arn
  role       = aws_iam_role.IAM_Role_aws_lambda_function_verifica-canal-farmacopeia.name
}

resource "aws_cognito_user_pool" "CogUPoolOIC" {
  name                       = "CogUPoolOIC"
  auto_verified_attributes   = ["email"]
  deletion_protection        = "INACTIVE"
  mfa_configuration          = "ON"
  sms_authentication_message = "Your verification code is {####}"
  user_pool_tier             = "LITE"
  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }
  device_configuration {
    challenge_required_on_new_device      = false
    device_only_remembered_on_user_prompt = false
  }
  password_policy {
    minimum_length                   = 8
    password_history_size            = 0
    require_lowercase                = true
    require_numbers                  = true
    require_symbols                  = true
    require_uppercase                = true
    temporary_password_validity_days = 7
  }
  sign_in_policy {
    allowed_first_auth_factors = ["PASSWORD"]
  }
  software_token_mfa_configuration {
    enabled = false
  }
  tags = {
    Name           = "CogUPoolOIC"
    State          = "scan-sp-4"
    Struct8Creator = "Contato Struct"
  }
  user_pool_add_ons {
    advanced_security_mode = "OFF"
  }
  username_configuration {
    case_sensitive = false
  }
  verification_message_template {
    default_email_option = "CONFIRM_WITH_CODE"
    email_message        = "Your verification code is {####}"
    email_subject        = "Code for verification"
  }
}

resource "aws_cognito_user_pool_client" "CogClientDicionario" {
  name                                          = "CogClientDicionario"
  user_pool_id                                  = aws_cognito_user_pool.CogUPoolOIC.id
  allowed_oauth_flows                           = ["code"]
  allowed_oauth_flows_user_pool_client          = true
  allowed_oauth_scopes                          = ["openid"]
  auth_session_validity                         = 3
  callback_urls                                 = ["https://"]
  default_redirect_uri                          = "https://"
  enable_propagate_additional_user_context_data = false
  enable_token_revocation                       = true
  explicit_auth_flows                           = ["CUSTOM_AUTH_FLOW_ONLY"]
  logout_urls                                   = ["https://"]
  prevent_user_existence_errors                 = "LEGACY"
  refresh_token_validity                        = 30
}
