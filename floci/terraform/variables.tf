variable "aws_region" {
  description = "Synthetic AWS region used by Floci"
  type        = string
  default     = "us-east-1"
}

variable "floci_endpoint" {
  description = "Floci AWS API endpoint"
  type        = string
  default     = "http://localhost:4566"
}

variable "ami_ids" {
  description = "AMI IDs output by the Floci Packer build"
  type        = map(string)
}

variable "instance_type" {
  description = "EC2 instance type emulated by Floci"
  type        = string
  default     = "t3.micro"
}
