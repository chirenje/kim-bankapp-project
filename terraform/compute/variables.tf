variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-3"
}

variable "project_name" {
  description = "Prefix for resource names"
  type        = string
  default     = "bankappkim"
}

variable "state_bucket" {
  description = "S3 bucket holding the Terraform states (network outputs are read from here)"
  type        = string
  default     = "bankappkim-tfstate-678080237742-eu-west-3"
}

variable "bastion_instance_type" {
  description = "Instance size for the bastion (small: it only forwards SSH)"
  type        = string
  default     = "t3.micro"
}