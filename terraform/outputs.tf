output "instance_ids" {
  description = "EC2 instance IDs keyed by operating system"
  value       = { for os, instance in aws_instance.nginx : os => instance.id }
}

output "public_ips" {
  description = "Public IPv4 addresses keyed by operating system"
  value       = { for os, instance in aws_instance.nginx : os => instance.public_ip }
}

output "website_urls" {
  description = "Nginx URLs keyed by operating system"
  value       = { for os, instance in aws_instance.nginx : os => "http://${instance.public_ip}" }
}
