variable "aws_region" {
  description = "AWS region containing the AMI and target subnet"
  type        = string
  default     = "us-east-1"
}

variable "ami_ids" {
  description = "Map of OS names to AMI IDs created by the Packer build"
  type        = map(string)
}

variable "instance_type" {
  description = "EC2 instance type for the Nginx instance"
  type        = string
  default     = "t3.micro"
}

variable "vpc_id" {
  description = "ID of the VPC where the instance will be launched"
  type        = string
}

variable "subnet_id" {
  description = "ID of a subnet in the VPC with a route to the internet"
  type        = string
}
