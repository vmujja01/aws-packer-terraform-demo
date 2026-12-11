terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region     = var.aws_region
  access_key = "test"
  secret_key = "test"

  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_region_validation      = true
  skip_requesting_account_id  = true

  endpoints {
    ec2 = var.floci_endpoint
  }
}

resource "aws_vpc" "nginx" {
  cidr_block           = "10.99.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "floci-nginx"
  }
}

resource "aws_subnet" "nginx" {
  vpc_id                  = aws_vpc.nginx.id
  cidr_block              = "10.99.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "floci-nginx"
  }
}

resource "aws_security_group" "nginx" {
  name_prefix = "floci-nginx-"
  description = "Allow HTTP access to Floci Nginx containers"
  vpc_id      = aws_vpc.nginx.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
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
    Name = "floci-nginx"
  }
}

resource "aws_instance" "nginx" {
  for_each                    = var.ami_ids
  ami                         = each.value
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.nginx.id
  vpc_security_group_ids      = [aws_security_group.nginx.id]
  associate_public_ip_address = true
  user_data                   = "#!/bin/sh\nnginx\n"

  tags = {
    Name = "floci-nginx-${each.key}"
  }
}
