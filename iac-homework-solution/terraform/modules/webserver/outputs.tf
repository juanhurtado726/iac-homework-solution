output "public_ip" {
  description = "Public IP address of the web VM."
  value       = aws_instance.web.public_ip
}

output "web_url" {
  description = "URL of the exposed web page."
  value       = "http://${aws_instance.web.public_ip}"
}

output "instance_id" {
  description = "EC2 instance ID."
  value       = aws_instance.web.id
}
