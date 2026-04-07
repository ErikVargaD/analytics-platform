# --------------------------------------------------------------------- #
#                           Snowflake Module                            #
# Creates databases, warehouse, storage integration, and external stage #
# --------------------------------------------------------------------- #

terraform {
  required_providers {
    snowflake = {
      source  = "Snowflake-Labs/snowflake"
      version = "~> 0.89"
    }
  }
}

# Variables
variable "environment" {
  description = "Environment name"
  type        = string
}

variable "warehouse_size" {
  description = "Warehouse size"
  type        = string
  default     = "XSMALL"
}

variable "aws_s3_bucket" {
  description = "AWS S3 bucket name"
  type        = string
}

variable "aws_iam_role_arn" {
  description = "AWS IAM role ARN for Snowflake"
  type        = string
}

variable "aws_external_id" {
  description = "AWS external ID"
  type        = string
}

# ---------------------------------------------------------------- #
#                             Databases                            #
# ---------------------------------------------------------------- #

resource "snowflake_database" "raw" {
  name    = "${upper(var.environment)}_RAW"
  comment = "Raw data from sources (exactly as landed from S3)"

  data_retention_time_in_days = 1
}

resource "snowflake_database" "staging" {
  name    = "${upper(var.environment)}_STAGING"
  comment = "Staging layer - cleaned, typed, 1:1 with raw"

  data_retention_time_in_days = 7
}

resource "snowflake_database" "analytics" {
  name    = "${upper(var.environment)}_ANALYTICS"
  comment = "Analytics layer - business-ready marts (facts and dimensions)"

  data_retention_time_in_days = 30
}

# ---------------------------------------------------------------- #
#                           Warehouse                              #
# ---------------------------------------------------------------- #

resource "snowflake_warehouse" "analytics" {
  name           = "${upper(var.environment)}_ANALYTICS_WH"
  warehouse_size = var.warehouse_size

  auto_suspend            = 300  # 5 minutes
  auto_resume             = true
  initially_suspended     = true
  max_cluster_count       = 1
  min_cluster_count       = 1
  scaling_policy          = "STANDARD"
  
  comment = "Analytics warehouse for dbt transformations and BI queries"
}

# ---------------------------------------------------------------- #
#            Storage Integration (Links Snowflake to S3)           #
# ---------------------------------------------------------------- #

resource "snowflake_storage_integration" "s3" {
  name = "${upper(var.environment)}_S3_INTEGRATION"

  type    = "EXTERNAL_STAGE"
  enabled = true

  storage_allowed_locations = [
    "s3://${var.aws_s3_bucket}/"
  ]

  storage_provider         = "S3"
  storage_aws_role_arn     = var.aws_iam_role_arn
  storage_aws_external_id  = var.aws_external_id

  comment = "Integration for accessing S3 data lake"
}

# ---------------------------------------------------------------- #
#               External Stage (Points to S3 path)                 #
# ---------------------------------------------------------------- #

resource "snowflake_stage" "s3_raw" {
  name     = "S3_STAGE"
  database = snowflake_database.raw.name
  schema   = "PUBLIC"

  url = "s3://${var.aws_s3_bucket}/raw/"

  storage_integration = snowflake_storage_integration.s3.name

  file_format = "TYPE = CSV SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '\"'"

  comment = "External stage pointing to S3 raw data"
}

# ---------------------------------------------------------------- #
#     Schemas (optional - Snowflake creates PUBLIC by default)     #
# ---------------------------------------------------------------- #

resource "snowflake_schema" "raw_public" {
  database = snowflake_database.raw.name
  name     = "PUBLIC"
  comment  = "Public schema for raw tables"
}

resource "snowflake_schema" "staging_public" {
  database = snowflake_database.staging.name
  name     = "PUBLIC"
  comment  = "Public schema for staging views"
}

resource "snowflake_schema" "analytics_public" {
  database = snowflake_database.analytics.name
  name     = "PUBLIC"
  comment  = "Public schema for marts"
}

# ---------------------------------------------------------------- #
#                             Outputs                              #
# ---------------------------------------------------------------- #

output "warehouse_name" {
  description = "Warehouse name"
  value       = snowflake_warehouse.analytics.name
}

output "database_names" {
  description = "Database names"
  value = {
    raw       = snowflake_database.raw.name
    staging   = snowflake_database.staging.name
    analytics = snowflake_database.analytics.name
  }
}

output "storage_integration_name" {
  description = "Storage integration name"
  value       = snowflake_storage_integration.s3.name
}

output "external_stage_name" {
  description = "External stage name"
  value       = snowflake_stage.s3_raw.name
}
