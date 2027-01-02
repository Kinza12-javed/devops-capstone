# outputs.tf - apply ke baad server ki public IP screen par dikhao
output "k3s_ip" {
  value = aws_instance.k3s.public_ip
}
