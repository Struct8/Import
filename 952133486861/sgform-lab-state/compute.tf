data "aws_ami" "AMI_Data_Source_ec2-sgform" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-6.1-x86_64"]
  }
}

resource "aws_instance" "ec2-sgform" {
  subnet_id              = aws_subnet.snet-sgform-a.id
  ami                    = data.aws_ami.AMI_Data_Source_ec2-sgform.id
  iam_instance_profile   = aws_iam_instance_profile.ec2-sgform_profile.name
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.instance_ec2-sgform_group.id]
  lifecycle {
    ignore_changes = [user_data]
  }
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }
  root_block_device {
    encrypted   = true
    iops        = 3000
    throughput  = 125
    volume_size = 8
    volume_type = "gp3"
  }
  tags = {
    Name           = "ec2-sgform"
    State          = "sgform-lab-state"
    Struct8Creator = "Contato Struct"
  }
}
