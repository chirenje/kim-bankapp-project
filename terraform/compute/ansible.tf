# BANKKIM-12: Ansible control node in private subnet 1 (reached only via the bastion)
resource "aws_instance" "ansible" {
  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = var.ansible_instance_type
  subnet_id              = local.network.private_subnet_ids[0]
  vpc_security_group_ids = [local.network.ansible_sg_id]
  key_name               = local.network.key_pair_name
  iam_instance_profile   = aws_iam_instance_profile.ec2_ssm.name
  user_data              = file("${path.module}/ansible-userdata.sh")

  metadata_options {
    http_tokens   = "required"
    http_endpoint = "enabled"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 8
    encrypted   = true
  }

  lifecycle {
    ignore_changes = [ami, user_data]
  }

  tags = {
    Name = "${var.project_name}-ansible"
    Role = "ansible"
  }
}

