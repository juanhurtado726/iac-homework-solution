output "web_url" {
  description = "Open this URL to verify the exposed HTML page."
  value       = module.webserver.web_url
}

output "public_ip" {
  description = "Public IP address of the EC2 virtual machine."
  value       = module.webserver.public_ip
}

output "instance_id" {
  description = "EC2 instance ID."
  value       = module.webserver.instance_id
}

output "vpc_id" {
  description = "Created VPC ID."
  value       = module.network.vpc_id
}

output "public_subnet_id" {
  description = "Created public subnet ID."
  value       = module.network.public_subnet_id
}
