# Image storage

resource "aws_ecr_repository" "api" {
  name                 = "deploy-api"
  image_tag_mutability = "IMMUTABLE"

  # Lets "terraform destroy" delete the repository while it still holds images.
  force_delete = true
}

# Firewall. Without a vpc_id, AWS uses the default network.

resource "aws_security_group" "server" {
  name        = "deploy-api-server"
  description = "HTTP in, everything out"
}

resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.server.id
  description       = "HTTP from anywhere"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.server.id
  description       = "The server must reach ECR and SSM"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# Server

# Amazon keeps the ID of its newest Amazon Linux 2023 image under this name.
data "aws_ssm_parameter" "amazon_linux" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "server" {
  ami                    = data.aws_ssm_parameter.amazon_linux.insecure_value
  instance_type          = "t3.micro"
  iam_instance_profile   = aws_iam_instance_profile.server.name
  vpc_security_group_ids = [aws_security_group.server.id]

  # Metadata requests must carry a token (IMDSv2).
  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }

  tags = {
    Name = "deploy-api"
  }
}
