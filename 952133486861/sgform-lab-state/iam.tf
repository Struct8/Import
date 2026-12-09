resource "aws_iam_instance_profile" "ec2-sgform_profile" {
  name = "ec2-sgform_profile"
  role = aws_iam_role.ec2-sgform_role.name
  tags = {
    Name           = "ec2-sgform_profile"
    State          = "sgform-lab-state"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_iam_role" "ec2-sgform_role" {
  name = "ec2-sgform_role"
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
    Name           = "ec2-sgform_role"
    State          = "sgform-lab-state"
    Struct8Creator = "Contato Struct"
  }
}
