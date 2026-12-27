# The rules are inside the security group: the generator writes each one apart, so the
# switch has to import them.
resource "aws_vpc" "main" {
  cidr_block = "10.77.0.0/24"

  tags = {
    Name = local.name
  }
}

resource "aws_security_group" "clients" {
  name        = "${local.name}-clients"
  description = "HTTPS from the network of the lab"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.main.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
