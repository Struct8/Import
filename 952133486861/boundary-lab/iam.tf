resource "aws_iam_instance_profile" "boundary-lab-asg_profile" {
  name = "boundary-lab-asg_profile"
  role = aws_iam_role.boundary-lab-asg_role.name
  tags = {
    Name           = "boundary-lab-asg_profile"
    State          = "boundary-lab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_policy" "boundary-lab-fn-limit" {
  name = "boundary-lab-fn-limit"
  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "FunctionLimit",
      "Effect": "Allow",
      "Action": ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents", "iam:GetPolicy", "iam:GetPolicyVersion", "iam:ListPolicyVersions", "iam:CreatePolicyVersion", "iam:DeletePolicyVersion"],
      "Resource": "*"
    }
  ]
}
  EOF
  lifecycle {
    create_before_destroy = true
  }
  tags = {
    Name           = "boundary-lab-fn-limit"
    State          = "boundary-lab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_policy" "boundary-lab-quarantine" {
  name = "boundary-lab-quarantine"
  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "InstanceLimit",
      "Effect": "Allow",
      "Action": ["s3:GetObject", "logs:CreateLogStream", "logs:PutLogEvents"],
      "Resource": "*"
    }
  ]
}
  EOF
  lifecycle {
    create_before_destroy = true
    ignore_changes        = [policy]
  }
  tags = {
    Name           = "boundary-lab-quarantine"
    State          = "boundary-lab"
    Struct8Creator = "Contato Struct"
  }
}

data "aws_iam_policy_document" "lambda_function_boundary-lab-response_st_boundary-lab_doc" {
  statement {
    sid       = "AllowEditPermissionsBoundary"
    effect    = "Allow"
    actions   = ["iam:CreatePolicyVersion", "iam:DeletePolicyVersion", "iam:GetPolicy", "iam:GetPolicyVersion", "iam:ListPolicyVersions"]
    resources = [aws_iam_policy.boundary-lab-quarantine.arn]
  }
}

resource "aws_iam_policy" "lambda_function_boundary-lab-response_st_boundary-lab" {
  name        = "lambda_function_boundary-lab-response_st_boundary-lab"
  description = "Access Policy for boundary-lab-response"
  policy      = data.aws_iam_policy_document.lambda_function_boundary-lab-response_st_boundary-lab_doc.json
}

resource "aws_iam_role" "boundary-lab-asg_role" {
  name = "boundary-lab-asg_role"
  assume_role_policy = jsonencode({
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "ec2.amazonaws.com"
      }
    }
  ]
})
  force_detach_policies = false
  max_session_duration  = 3600
  path                  = "/"
  permissions_boundary  = aws_iam_policy.boundary-lab-quarantine.arn
  tags = {
    Name           = "boundary-lab-asg_role"
    State          = "boundary-lab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_role" "boundary-lab-response_role" {
  name = "boundary-lab-response_role"
  assume_role_policy = jsonencode({
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "lambda.amazonaws.com"
      }
    }
  ]
})
  force_detach_policies = false
  max_session_duration  = 3600
  path                  = "/"
  permissions_boundary  = aws_iam_policy.boundary-lab-fn-limit.arn
  tags = {
    Name           = "boundary-lab-response_role"
    State          = "boundary-lab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_role" "boundary-lab-role" {
  name = "boundary-lab-role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {"Service": "ec2.amazonaws.com"},
      "Action": "sts:AssumeRole"
    }
  ]
}
  EOF
  force_detach_policies = false
  max_session_duration  = 3600
  path                  = "/"
  permissions_boundary  = "arn:aws:iam::aws:policy/job-function/ViewOnlyAccess"
  tags = {
    Name           = "boundary-lab-role"
    State          = "boundary-lab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_role_policy_attachment" "lambda_function_boundary-lab-response_st_boundary-lab_attach" {
  policy_arn = aws_iam_policy.lambda_function_boundary-lab-response_st_boundary-lab.arn
  role       = aws_iam_role.boundary-lab-response_role.name
}
