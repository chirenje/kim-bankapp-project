output "staging_db_address" {
  description = "Hostname of the staging database (used in DB_URL)"
  value       = aws_db_instance.staging.address
}

output "staging_db_port" {
  description = "Port of the staging database"
  value       = aws_db_instance.staging.port
}

output "staging_db_name" {
  description = "Database (schema) name"
  value       = aws_db_instance.staging.db_name
}

output "staging_db_secret_arn" {
  description = "Secrets Manager ARN of the AWS-managed master password"
  value       = aws_db_instance.staging.master_user_secret[0].secret_arn
}
