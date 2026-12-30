data "aws_ami" "AMI_Data_Source_ec2-connect-server" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-6.1-arm64"]
  }
}

resource "aws_instance" "ec2-connect-server" {
  subnet_id                   = aws_subnet.ec2-connect-public.id
  ami                         = data.aws_ami.AMI_Data_Source_ec2-connect-server.id
  associate_public_ip_address = true
  iam_instance_profile        = aws_iam_instance_profile.ec2-connect-server_profile.name
  instance_type               = "t4g.small"
  vpc_security_group_ids      = [aws_security_group.instance_ec2-connect-server_group.id]
  credit_specification {
    cpu_credits = "standard"
  }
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
    Name           = "ec2-connect-server"
    State          = "ec2-connect-lab"
    Struct8Creator = "Contato Struct"
  }
  depends_on = [aws_route_table_association.aws_route_table_association_ec2_connect_public_ec2_connect_rt, aws_route.route_ec2-connect-rt_to_ec2-connect-igw_ipv4]
}
