output "vpc_id" {
  description = "ID of the bankappkim VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of the two public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of the two private subnets"
  value       = aws_subnet.private[*].id
}

output "internet_gateway_id" {
  description = "ID of the internet gateway"
  value       = aws_internet_gateway.main.id
}

output "public_route_table_id" {
  description = "ID of the public route table"
  value       = aws_route_table.public.id
}

output "nat_gateway_id" {
  description = "ID of the NAT gateway"
  value       = aws_nat_gateway.main.id
}

output "nat_public_ip" {
  description = "Public IP of the NAT gateway (outbound IP of private servers)"
  value       = aws_eip.nat.public_ip
}

output "private_route_table_id" {
  description = "ID of the private route table"
  value       = aws_route_table.private.id
}

output "bastion_sg_id" {
  description = "ID of the bastion security group"
  value       = aws_security_group.bastion.id
}

output "application_sg_id" {
  description = "ID of the application security group"
  value       = aws_security_group.application.id
}

output "ansible_sg_id" {
  description = "ID of the Ansible security group"
  value       = aws_security_group.ansible.id
}

output "alb_sg_id" {
  description = "ID of the ALB security group"
  value       = aws_security_group.alb.id
}

output "rds_sg_id" {
  description = "ID of the RDS security group"
  value       = aws_security_group.rds.id
}

output "jenkins_sg_id" {
  description = "ID of the Jenkins security group"
  value       = aws_security_group.jenkins.id
}

output "sonarqube_sg_id" {
  description = "ID of the SonarQube security group"
  value       = aws_security_group.sonarqube.id
}

output "nexus_sg_id" {
  description = "ID of the Nexus security group"
  value       = aws_security_group.nexus.id
}

output "key_pair_name" {
  description = "Name of the EC2 key pair (use as key_name on instances)"
  value       = aws_key_pair.main.key_name
}

output "app_staging_sg_id" {
  description = "ID of the staging app SG (attached to the staging Docker host)"
  value       = aws_security_group.app_staging.id
}

