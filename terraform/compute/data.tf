# Read the network outputs (VPC, subnets, SGs, key pair) from the network state
data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket = var.state_bucket
    key    = "network/terraform.tfstate"
    region = var.aws_region
  }
}

# Latest Amazon Linux 2023 AMI, published by AWS in SSM Parameter Store
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

locals {
  network = data.terraform_remote_state.network.outputs
}