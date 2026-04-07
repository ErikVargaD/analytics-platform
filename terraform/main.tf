# ---------------------------------------------------------------- #
#                   Main Terraform Configuration                   #
#                Creates all infrastructure modules                #
# ---------------------------------------------------------------- #

terraform {
  required_version = ">= 1.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    snowflake = {
      source  = "Snowflake-Labs/snowflake"
      version = "~> 0.89"
    }
  }
  
  # Remote state configuration
  backend "s3" {
    bucket         = "analytics-platform-terraform-state"
    key            = "terraform.tfstate"
    region         = "eu-west-3"
    dynamodb_table = "analytics-platform-terraform-locks"
    encrypt        = true
  }
}

# ---------------------------------------------------------------- #
#                            Providers                             #
# ---------------------------------------------------------------- #
provider "aws" {
  region = var.aws_region
  
  default_tags {
    tags = {
      Project     = "analytics-platform"
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}

provider "snowflake" {
  account  = var.snowflake_account
  user     = var.snowflake_user
  password = var.snowflake_password
  role     = var.snowflake_role
}

# ---------------------------------------------------------------- #
#                             Modules                              #
# ---------------------------------------------------------------- #

module "vpc" {
  source = "./modules/vpc"
  
  environment        = var.environment
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
}

module "s3_data_lake" {
  source = "./modules/s3"
  
  environment        = var.environment
  bucket_name        = var.s3_bucket_name
  versioning_enabled = true
  
  lifecycle_rules    = var.s3_lifecycle_rules
}

module "iam" {
  source = "./modules/iam"
  
  environment           = var.environment
  s3_bucket_arn         = module.s3_data_lake.bucket_arn
  snowflake_external_id = var.snowflake_external_id
}

module "snowflake" {
  source = "./modules/snowflake"
  
  environment          = var.environment
  warehouse_size       = var.snowflake_warehouse_size
  aws_s3_bucket        = module.s3_data_lake.bucket_name
  aws_iam_role_arn     = module.iam.snowflake_role_arn
  aws_external_id      = var.snowflake_external_id
}

module "airbyte" {
  source = "./modules/airbyte"

  airbyte_server_url    = var.airbyte_server_url
  s3_bucket_name        = module.s3_data_lake.bucket_name
  aws_access_key_id     = module.iam.airbyte_access_key_id
  aws_secret_access_key = module.iam.airbyte_secret_access_key
  postgres_host         = var.postgres_host
  postgres_database     = var.postgres_database
  postgres_user         = var.postgres_user
  postgres_password     = var.postgres_password
}

# ---------------------------------------------------------------- #
#                             Outputs                              #
# ---------------------------------------------------------------- #

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "s3_bucket_name" {
  description = "Data lake S3 bucket name"
  value       = module.s3_data_lake.bucket_name
}

output "snowflake_warehouse" {
  description = "Snowflake warehouse name"
  value       = module.snowflake.warehouse_name
}

output "snowflake_databases" {
  description = "Snowflake database names"
  value       = module.snowflake.database_names
}

output "airbyte_access_key_id" {
  description = "Airbyte AWS access key ID for S3 destination"
  value       = module.iam.airbyte_access_key_id
}

output "airbyte_secret_access_key" {
  description = "Airbyte AWS secret access key"
  value       = module.iam.airbyte_secret_access_key
  sensitive   = true
}

output "snowflake_setup_warning" {
  description = "Instructions for completing Snowflake IAM setup"
  value       = module.iam.snowflake_setup_warning
}