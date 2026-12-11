packer {
  required_plugins {
    amazon = {
      source  = "github.com/hashicorp/amazon"
      version = ">= 1.3.0, < 2.0.0"
    }
  }
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "ami_name_prefix" {
  type    = string
  default = "nginx"
}

source "amazon-ebs" "amazon_linux_2023" {
  region        = var.aws_region
  instance_type = var.instance_type
  ssh_username  = "ec2-user"

  source_ami_filter {
    filters = {
      name                = "al2023-ami-*-kernel-*-x86_64"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    owners      = ["137112412989"]
    most_recent = true
  }

  ami_name = "${var.ami_name_prefix}-al2023-${formatdate("YYYYMMDDhhmmss", timestamp())}"

  tags = {
    BaseOS = "Amazon Linux 2023"
    Name   = "${var.ami_name_prefix}-al2023"
  }
}

source "amazon-ebs" "ubuntu" {
  region        = var.aws_region
  instance_type = var.instance_type
  ssh_username  = "ubuntu"

  source_ami_filter {
    filters = {
      name                = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    owners      = ["099720109477"]
    most_recent = true
  }

  ami_name = "${var.ami_name_prefix}-ubuntu-2404-${formatdate("YYYYMMDDhhmmss", timestamp())}"

  tags = {
    BaseOS = "Ubuntu 24.04 LTS"
    Name   = "${var.ami_name_prefix}-ubuntu-2404"
  }
}

build {
  name    = "amazon_linux_2023"
  sources = ["source.amazon-ebs.amazon_linux_2023"]

  provisioner "shell" {
    script          = "${path.root}/scripts/install-nginx.sh"
    execute_command = "chmod +x {{ .Path }}; sudo {{ .Path }}"
  }

  post-processor "manifest" {
    output     = "manifest.json"
    strip_path = true
    custom_data = {
      os = "amazon_linux_2023"
    }
  }
}

build {
  name    = "ubuntu"
  sources = ["source.amazon-ebs.ubuntu"]

  provisioner "shell" {
    script          = "${path.root}/scripts/install-nginx.sh"
    execute_command = "chmod +x {{ .Path }}; sudo {{ .Path }}"
  }

  post-processor "manifest" {
    output     = "manifest.json"
    strip_path = true
    custom_data = {
      os = "ubuntu"
    }
  }
}
