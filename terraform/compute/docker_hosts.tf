# BANKKIM-12: one Docker host per environment, in different AZs
locals {
  docker_hosts = {
    staging = { subnet_index = 0 }
    prod    = { subnet_index = 1 }
  }
}

resource "aws_instance" "docker" {
  for_each = local.docker_hosts

  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = var.docker_instance_type
  subnet_id              = local.network.private_subnet_ids[each.value.subnet_index]
  vpc_security_group_ids = each.key == "staging" ? [local.network.application_sg_id, local.network.app_staging_sg_id] : [local.network.application_sg_id]
  key_name               = local.network.key_pair_name
  iam_instance_profile   = aws_iam_instance_profile.ec2_ssm.name

  user_data = templatefile("${path.module}/docker-host-userdata.sh.tftpl", {
    hostname           = "${var.project_name}-docker-${each.key}"
    ansible_public_key = trimspace(file(pathexpand(var.ansible_public_key_path)))
  })

  metadata_options {
    http_tokens   = "required"
    http_endpoint = "enabled"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 20
    encrypted   = true
  }

  lifecycle {
    ignore_changes = [ami, user_data]
  }

  tags = {
    Name        = "${var.project_name}-docker-${each.key}"
    Role        = "docker-host"
    Environment = each.key
  }
}

