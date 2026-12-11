output "instance_ids" {
  description = "Floci EC2 instance IDs keyed by operating system"
  value       = { for os, instance in aws_instance.nginx : os => instance.id }
}

output "private_ips" {
  description = "Floci private IP addresses keyed by operating system"
  value       = { for os, instance in aws_instance.nginx : os => instance.private_ip }
}
