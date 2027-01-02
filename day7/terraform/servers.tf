# servers.tf - SSH key, Security Group (22 SSH, 30080 app) aur 1 server t3.small
resource "aws_key_pair" "this" {
  key_name   = "kinza-day7-key"
  public_key = file(pathexpand("~/.ssh/day5-key.pub"))
}

resource "aws_security_group" "k3s" {
  name        = "kinza-day7-k3s-sg"
  description = "Day 7 k3s server"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 30080
    to_port     = 30080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "kinza-day7-k3s-sg"
  }
}

resource "aws_instance" "k3s" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.small"
  key_name               = aws_key_pair.this.key_name
  vpc_security_group_ids = [aws_security_group.k3s.id]

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = {
    Name = "kinza-day7-k3s"
  }
}
