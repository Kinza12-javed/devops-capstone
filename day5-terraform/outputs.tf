# Module ke output ko bahar dikhao
output "public_ip" {
  value = module.web.public_ip
}

output "url" {
  value = "http://${module.web.public_ip}"
}

output "ssh_command" {
  value = "ssh -i ~/.ssh/day5-key ubuntu@${module.web.public_ip}"
}
