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

variable "db_instance_class" {
  description = "RDS instance size (free-tier eligible)"
  type        = string
  default     = "db.t4g.micro"
}

variable "multi_az" {
  description = "Keep a standby copy in a second AZ with automatic failover (doubles the cost)"
  type        = bool
  default     = true
}
