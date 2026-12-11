
variable "aws_region" {
  description = "AWS region for Bankappkim infrastructure"
  type        = string
  default     = "eu-west-3"
}

variable "project_name" {
  description = "Project identifier used for resource naming"
  type        = string
  default     = "bankappkim"
}

variable "vpc_cidr" {
  description = "CIDR range for the shared Bankappkim VPC"
  type        = string
  default     = "172.16.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR ranges for the two public subnets"
  type        = list(string)
  default     = ["172.16.1.0/24", "172.16.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR ranges for the two private subnets"
  type        = list(string)
  default     = ["172.16.3.0/24", "172.16.4.0/24"]
}

variable "bastion_ssh_cidr" {
  description = "Your public IP in CIDR form (x.x.x.x/32), the only address allowed to SSH to the bastion"
  type        = string

  validation {
    condition     = can(cidrhost(var.bastion_ssh_cidr, 0)) && endswith(var.bastion_ssh_cidr, "/32")
    error_message = "bastion_ssh_cidr must be a single IP in /32 form, e.g. 203.0.113.10/32."
  }
}

variable "public_key_path" {
  description = "Path to the SSH public key uploaded to AWS (private key stays on the admin's machine)"
  type        = string
  default     = "~/.ssh/bankappkim.pub"
}
