# BANKKIM-11: hardened bastion host in public subnet 1
resource "aws_instance" "bastion" {
  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = var.bastion_instance_type
  subnet_id              = local.network.public_subnet_ids[0]
  vpc_security_group_ids = [local.network.bastion_sg_id]
  key_name               = local.network.key_pair_name
  iam_instance_profile   = aws_iam_instance_profile.ec2_ssm.name
  user_data              = file("${path.module}/bastion-userdata.sh")

  # IMDSv2 only: blocks a common credential-theft attack (SSRF)
  metadata_options {
    http_tokens   = "required"
    http_endpoint = "enabled"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 8
    encrypted   = true
  }

  # Don't rebuild the bastion every time AWS publishes a new AMI
  lifecycle {
    ignore_changes = [ami, user_data]
  }

  tags = {
    Name = "${var.project_name}-bastion"
    Role = "bastion"
  }
}

