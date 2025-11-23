output "instance_public_ip" {
  description = "Public IP of the Nginx EC2 instance"
  value       = aws_instance.nginx.public_ip
}

output "instance_public_dns" {
  description = "Public DNS of the Nginx EC2 instance"
  value       = aws_instance.nginx.public_dns
}

output "nginx_url" {
  description = "Convenient HTTP URL for the Nginx server"
  value       = "http://${aws_instance.nginx.public_ip}"
}