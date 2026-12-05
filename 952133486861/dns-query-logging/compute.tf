data "aws_ami" "AMI_Data_Source_ec2-pedidos" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-6.1-x86_64"]
  }
}

resource "aws_instance" "ec2-pedidos" {
  subnet_id              = aws_subnet.snet-app-a.id
  ami                    = data.aws_ami.AMI_Data_Source_ec2-pedidos.id
  iam_instance_profile   = aws_iam_instance_profile.ec2-pedidos_profile.name
  instance_type          = "t3.nano"
  vpc_security_group_ids = [aws_security_group.instance_ec2-pedidos_group.id]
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
    Struct8Debug   = "7qenvRmMBh4QZZHsx1Nnr"
    Name           = "ec2-pedidos"
    State          = "dns-query-logging"
    Struct8Creator = "Contato Struct"
  }
}
