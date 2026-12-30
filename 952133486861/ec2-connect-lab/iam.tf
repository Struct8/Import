resource "aws_iam_instance_profile" "ec2-connect-server_profile" {
  name = "ec2-connect-server_profile"
  role = aws_iam_role.ec2-connect-server_role.name
  tags = {
    Name           = "ec2-connect-server_profile"
    State          = "ec2-connect-lab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_role" "ec2-connect-server_role" {
  name = "ec2-connect-server_role"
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
  tags = {
    Name           = "ec2-connect-server_role"
    State          = "ec2-connect-lab"
    Struct8Creator = "Contato Struct"
  }
}
