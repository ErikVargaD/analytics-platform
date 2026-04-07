# ---------------------------------------------------------------- #
#              Production Environment Configuration                #
# ---------------------------------------------------------------- #

environment = "prod"

# AWS Configuration
aws_region         = "us-east-1"
vpc_cidr           = "10.1.0.0/16"  # Different CIDR from dev to avoid conflicts
availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]  # 3 AZs for high availability

# S3 Configuration
s3_bucket_name = "analytics-platform-prod-data-lake"

# Production lifecycle - keep data longer, more tiers
s3_lifecycle_rules = [
  {
    id                         = "archive_prod_data"
    enabled                    = true
    transition_days_to_ia      = 90    # Move to IA after 90 days
    transition_days_to_glacier = 365   # Move to Glacier after 1 year
    expiration_days            = 2555  # Delete after 7 years
  }
]

# Snowflake Configuration
# Set these via environment variables or use AWS Secrets Manager:
#
# export TF_VAR_snowflake_account="abc12345"
# export TF_VAR_snowflake_user="terraform_prod_user"
# export TF_VAR_snowflake_password="$(aws secretsmanager get-secret-value --secret-id prod/snowflake/password --query SecretString --output text)"

snowflake_warehouse_size = "LARGE"
snowflake_external_id    = "snowflake_prod_external_id"

# Snowflake AWS account ID
snowflake_aws_account_id = ""  # Leave empty initially, update after DESC STORAGE INTEGRATION

# Airbyte Configuration
airbyte_server_url = "https://airbyte.yourcompany.com"

# PostgreSQL source
postgres_host     = "prod-db.com"
postgres_database = "ecommerce_prod"
postgres_user     = "airbyte_readonly"

# Set password via environment variable:
# export TF_VAR_postgres_password="$(aws secretsmanager get-secret-value --secret-id prod/postgres/airbyte --query SecretString --output text)"