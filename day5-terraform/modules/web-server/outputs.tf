# Module bahar ko ye value deta hai
output "public_ip" {
  value = aws_instance.web.public_ip
}
