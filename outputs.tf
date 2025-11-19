# -------------------------------
# Output VPC ID
# -------------------------------
output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

# -------------------------------
# Output Public Subnet IDs
# -------------------------------
output "public_subnets" {
  description = "IDs of public subnets"
  value       = aws_subnet.public[*].id
}

# -------------------------------
# Output Public IPs of Web Servers
# (Auto Scaling Group instances)
# -------------------------------
data "aws_instances" "asg_instances" {
  instance_tags = {
    Name = "web-asg-instance"
  }
}

output "web_instance_ips" {
  description = "Public IPs of web server instances"
  value       = data.aws_instances.asg_instances.public_ips
}
