output "ec2_public_ip" {
  description = "Public IP of your EC2 instance"
  value       = aws_instance.main.public_ip
}

output "ec2_public_dns" {
  description = "Public DNS of your EC2 instance"
  value       = aws_instance.main.public_dns
}

output "ssh_command" {
  description = "Copy paste this to SSH into your server"
  value       = "ssh -i ~/.ssh/terraform-key ec2-user@${aws_instance.main.public_ip}"
}

output "website_url" {
  description = "Open this in your browser"
  value       = "http://${aws_instance.main.public_ip}"
}

output "vpc_id" {
  description = "ID of the created VPC"
  value       = aws_vpc.main.id
}
