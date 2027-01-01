# Apply ke baad ye cheezein screen par dikhengi
output "web1_ip" {
  value = aws_instance.web1.public_ip
}

output "web2_ip" {
  value = aws_instance.web2.public_ip
}

output "vpc_id" {
  value = aws_vpc.main.id
}
