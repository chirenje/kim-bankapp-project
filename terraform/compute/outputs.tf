output "bastion_public_ip" {
  description = "Public IP of the bastion (SSH entry point)"
  value       = aws_instance.bastion.public_ip
}

output "bastion_instance_id" {
  description = "Instance ID of the bastion (used for SSM Session Manager)"
  value       = aws_instance.bastion.id
}
