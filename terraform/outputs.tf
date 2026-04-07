# ---------------------------------------------------------------- #
#                        Terraform Outputs                         #
# ---------------------------------------------------------------- #

output "environment" {
  description = "Environment name"
  value       = var.environment
}

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnet_ids
}

output "s3_bucket_name" {
  description = "Data lake S3 bucket name"
  value       = module.s3_data_lake.bucket_name
}

output "s3_bucket_arn" {
  description = "Data lake S3 bucket ARN"
  value       = module.s3_data_lake.bucket_arn
}

output "snowflake_iam_role_arn" {
  description = "IAM role ARN for Snowflake"
  value       = module.iam.snowflake_role_arn
}

output "snowflake_warehouse" {
  description = "Snowflake warehouse name"
  value       = module.snowflake.warehouse_name
}

output "snowflake_databases" {
  description = "Snowflake database names"
  value       = module.snowflake.database_names
}

output "snowflake_storage_integration" {
  description = "Snowflake storage integration name"
  value       = module.snowflake.storage_integration_name
}

output "airbyte_access_key_id" {
  description = "Airbyte AWS access key ID for S3 destination configuration"
  value       = module.iam.airbyte_access_key_id
}

output "airbyte_secret_access_key" {
  description = "Airbyte AWS secret access key"
  value       = module.iam.airbyte_secret_access_key
  sensitive   = true
}

output "snowflake_iam_role_arn" {
  description = "Snowflake IAM role ARN"
  value       = module.iam.snowflake_role_arn
}

output "snowflake_setup_warning" {
  description = "Next steps for completing Snowflake storage integration setup"
  value       = module.iam.snowflake_setup_warning
}