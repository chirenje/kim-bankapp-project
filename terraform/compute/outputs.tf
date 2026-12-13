output "bastion_public_ip" {
  description = "Public IP of the bastion (SSH entry point)"
  value       = aws_instance.bastion.public_ip
}

output "bastion_instance_id" {
  description = "Instance ID of the bastion (used for SSM Session Manager)"
  value       = aws_instance.bastion.id
}

output "ansible_private_ip" {
  description = "Private IP of the Ansible control node"
  value       = aws_instance.ansible.private_ip
}

output "docker_host_private_ips" {
  description = "Private IPs of the Docker hosts, by environment (used in the Ansible inventory)"
  value       = { for env, host in aws_instance.docker : env => host.private_ip }
}

