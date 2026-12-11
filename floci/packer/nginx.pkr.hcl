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

variable "floci_endpoint" {
  type    = string
  default = "http://localhost:4566"
}

source "amazon-ebs" "amazon_linux_2023" {
  region                     = var.aws_region
  source_ami                 = "ami-0abcdef1234567891"
  instance_type              = var.instance_type
  ssh_username               = "root"
  ssh_host                   = "127.0.0.1"
  ssh_port                   = 2222
  ssh_timeout                = "10m"
  custom_endpoint_ec2        = var.floci_endpoint
  access_key                 = "test"
  secret_key                 = "test"
  skip_credential_validation = true
  skip_region_validation     = true
  skip_metadata_api_check    = true

  ami_name = "floci-nginx-al2023-${formatdate("YYYYMMDDhhmmss", timestamp())}"

  tags = {
    BaseOS = "Amazon Linux 2023"
    Name   = "floci-nginx-al2023"
  }
}

source "amazon-ebs" "ubuntu" {
  region                     = var.aws_region
  source_ami                 = "ami-ubuntu2404-amd64"
  instance_type              = var.instance_type
  ssh_username               = "root"
  ssh_host                   = "127.0.0.1"
  ssh_port                   = 2222
  ssh_timeout                = "10m"
  custom_endpoint_ec2        = var.floci_endpoint
  access_key                 = "test"
  secret_key                 = "test"
  skip_credential_validation = true
  skip_region_validation     = true
  skip_metadata_api_check    = true

  ami_name = "floci-nginx-ubuntu2404-${formatdate("YYYYMMDDhhmmss", timestamp())}"

  tags = {
    BaseOS = "Ubuntu 24.04"
    Name   = "floci-nginx-ubuntu2404"
  }
}

build {
  sources = [
    "source.amazon-ebs.amazon_linux_2023",
    "source.amazon-ebs.ubuntu",
  ]

  provisioner "shell" {
    script          = "${path.root}/scripts/install-nginx.sh"
    execute_command = "chmod +x {{ .Path }}; {{ .Path }}"
  }

  post-processor "manifest" {
    output     = "manifest.json"
    strip_path = true
  }
}
