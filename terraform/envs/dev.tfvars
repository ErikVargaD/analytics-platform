# ---------------------------------------------------------------- #
#              Development Environment Configuration               #
# ---------------------------------------------------------------- #

environment = "dev"

# AWS Configuration
aws_region         = "eu-west-3"
vpc_cidr           = "10.0.0.0/16"
availability_zones = ["eu-west-3", "eu-west-3a"]

# S3 Configuration
s3_bucket_name = "analytics-platform-dev-data-lake"

# More aggressive lifecycle for dev
s3_lifecycle_rules = [
  {
    id                         = "archive_dev_data"
    enabled                    = true
    transition_days_to_ia      = 30   # Move to IA after 30 days
    transition_days_to_glacier = 90   # Move to Glacier after 90 days
    expiration_days            = 180  # Delete after 180 days
  }
]

# Snowflake Configuration
# Set these via environment variables or use AWS Secrets Manager:
#
# export TF_VAR_snowflake_account="abc12345"
# export TF_VAR_snowflake_user="terraform_user"
# export TF_VAR_snowflake_password="YourSecurePassword123!"

snowflake_warehouse_size = "XSMALL"
snowflake_external_id    = "snowflake_dev_external_id"

# Snowflake AWS account ID
snowflake_aws_account_id = ""  # Leave empty initially, update after DESC STORAGE INTEGRATION

# Airbyte Configuration
airbyte_server_url = "http://localhost:8000"
postgres_host = "postgres.example.com"
postgres_user = "airbyte_user"
postgres_database = "ecommerce"
postgres_password = "YourSecurePassword123!" # Set via environment variable