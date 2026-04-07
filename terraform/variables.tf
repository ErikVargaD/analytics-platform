# ---------------------------------------------------------------- #
#                       Terraform Variables                        # 
# ---------------------------------------------------------------- #

# ------------------------------------------------------ #
#                        General                         #
# ------------------------------------------------------ #
variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "analytics-platform"
}

# ------------------------------------------------------ #
#                           AWS                          #
# ------------------------------------------------------ #
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-3"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Availability zones"
  type        = list(string)
  default     = ["eu-west-3", "us-west-1"]
}

variable "s3_bucket_name" {
  description = "S3 bucket name for data lake"
  type        = string
}

variable "s3_lifecycle_rules" {
  description = "S3 lifecycle rules"
  type = list(object({
    id                          = string
    enabled                     = bool
    transition_days_to_ia       = number
    transition_days_to_glacier  = number
    expiration_days             = number
  }))
  default = [
    {
      id                         = "archive_old_data"
      enabled                    = true
      transition_days_to_ia      = 90
      transition_days_to_glacier = 365
      expiration_days            = 730
    }
  ]
}

# ------------------------------------------------------ #
#                       Snowflake                        #
# ------------------------------------------------------ #
variable "snowflake_account" {
  description = "Snowflake account identifier"
  type        = string
}

variable "snowflake_user" {
  description = "Snowflake username"
  type        = string
}

variable "snowflake_password" {
  description = "Snowflake password"
  type        = string
  sensitive   = true
}

variable "snowflake_role" {
  description = "Snowflake role"
  type        = string
  default     = "ACCOUNTADMIN"
}

variable "snowflake_warehouse_size" {
  description = "Snowflake warehouse size"
  type        = string
  default     = "XSMALL"
}

variable "snowflake_external_id" {
  description = "External ID for Snowflake IAM role trust"
  type        = string
  default     = "snowflake_external_id"
}

# ------------------------------------------------------ #
#                        Airbyte                         #
# ------------------------------------------------------ #
variable "airbyte_server_url" {
  description = "Airbyte server URL"
  type        = string
  default     = "http://localhost:8000"
}

variable "airbyte_workspace_id" {
  description = "Airbyte workspace ID"
  type        = string
  default     = ""
}

variable "postgres_host" {
  description = "PostgreSQL host for Airbyte source"
  type        = string
  default     = ""
}

variable "postgres_database" {
  description = "PostgreSQL database name"
  type        = string
  default     = "ecommerce"
}

variable "postgres_user" {
  description = "PostgreSQL username for Airbyte"
  type        = string
  default     = ""
}

variable "postgres_password" {
  description = "PostgreSQL password for Airbyte"
  type        = string
  sensitive   = true
  default     = ""
}