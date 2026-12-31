# 6 Launch templates for the web tier and the application tier
resource "aws_launch_template" "Web-LT" {
  name                   = "Web-LT"
  image_id               = "ami-03bb220679d2049ac"
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.Web-SG.id]

  iam_instance_profile {
    arn = aws_iam_instance_profile.test_profile.arn
  }
}

resource "aws_launch_template" "App-LT" {
  name                   = "App-LT"
  image_id               = "ami-03bb220679d2049ac"
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.App-SG.id]

  iam_instance_profile {
    arn = aws_iam_instance_profile.test_profile.arn
  }
}

