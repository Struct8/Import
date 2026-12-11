data "aws_ami" "AMI_Data_Source_boundary-lab-lt" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-6.1-x86_64"]
  }
}

resource "aws_launch_template" "boundary-lab-lt" {
  image_id               = data.aws_ami.AMI_Data_Source_boundary-lab-lt.id
  name                   = "boundary-lab-lt"
  instance_type          = "t3.micro"
  update_default_version = true
  user_data = base64encode(<<-EOFUData
#!/bin/bash

# --- BEGIN STRUCT8 VARIABLES ---
cat << 'EOFENV' > /etc/struct8_env
NAME="boundary-lab-asg"
REGION="${data.aws_region.current.region}"
ACCOUNT="${data.aws_caller_identity.current.account_id}"
EOFENV
cat /etc/struct8_env >> /etc/environment
sed 's/^/export /' /etc/struct8_env > /etc/profile.d/struct8_vars.sh
chmod +x /etc/profile.d/struct8_vars.sh
chmod 644 /etc/struct8_env
# --- END STRUCT8 VARIABLES ---


EOFUData
)
  vpc_security_group_ids = [aws_security_group.autoscaling_group_boundary-lab-asg_group.id]
  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      delete_on_termination = true
      encrypted             = true
      iops                  = 3000
      throughput            = 125
      volume_size           = 8
      volume_type           = "gp3"
    }
  }
  iam_instance_profile {
    name = aws_iam_instance_profile.boundary-lab-asg_profile.name
  }
  metadata_options {
    http_endpoint               = "enabled"
    http_put_response_hop_limit = 1
    http_tokens                 = "required"
  }
  tag_specifications {
    resource_type = "volume"
    tags = {
      Name           = "boundary-lab-asg"
      State          = "boundary-lab"
      Struct8Creator = "Contato Struct"
    }
  }
  tags = {
    Name           = "boundary-lab-lt"
    State          = "boundary-lab"
    Struct8Creator = "Contato Struct"
  }
}

resource "aws_autoscaling_group" "boundary-lab-asg" {
  name                    = "boundary-lab-asg"
  default_instance_warmup = 300
  desired_capacity        = 0
  health_check_type       = "EC2"
  max_instance_lifetime   = 0
  max_size                = 1
  metrics_granularity     = "1Minute"
  min_size                = 0
  termination_policies    = ["Default"]
  vpc_zone_identifier     = [aws_subnet.boundary-lab-subnet.id]
  launch_template {
    version = aws_launch_template.boundary-lab-lt.latest_version
    id      = aws_launch_template.boundary-lab-lt.id
  }
  tag {
    key                 = "Name"
    propagate_at_launch = true
    value               = "boundary-lab-asg"
  }
  tag {
    key                 = "State"
    propagate_at_launch = true
    value               = "boundary-lab"
  }
  tag {
    key                 = "Struct8Creator"
    propagate_at_launch = true
    value               = "Contato Struct"
  }
}

data "archive_file" "archive_struct8-templates_boundary-lab-response" {
  output_path = "${path.module}/struct8-templates_boundary-lab-response.zip"
  source_dir  = "${path.module}/.external_modules/struct8-templates/templates/s3-presigned-upload/v1/lambda/presign"
  type        = "zip"
}

resource "aws_lambda_function" "boundary-lab-response" {
  function_name                  = "boundary-lab-response"
  architectures                  = ["arm64"]
  filename                       = data.archive_file.archive_struct8-templates_boundary-lab-response.output_path
  handler                        = "index.handler"
  memory_size                    = 128
  publish                        = false
  reserved_concurrent_executions = -1
  role                           = aws_iam_role.boundary-lab-response_role.arn
  runtime                        = "nodejs22.x"
  source_code_hash               = data.archive_file.archive_struct8-templates_boundary-lab-response.output_base64sha256
  timeout                        = 10
  environment {
    variables = {
      NAME                                = "boundary-lab-response"
      REGION                              = data.aws_region.current.region
      ACCOUNT                             = data.aws_caller_identity.current.account_id
      AWS_IAM_PERMISSIONS_BOUNDARY_NAME_0 = "boundary-lab-quarantine"
    }
  }
  tags = {
    Name           = "boundary-lab-response"
    State          = "boundary-lab"
    Struct8Creator = "Contato Struct"
  }
  depends_on = [aws_iam_role_policy_attachment.lambda_function_boundary-lab-response_st_boundary-lab_attach]
}
