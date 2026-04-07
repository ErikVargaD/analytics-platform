# ---------------------------------------------------------------- #
#                           IAM Module                             #
#           Creates IAM roles for Snowflake and Airflow            #
# ---------------------------------------------------------------- #

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Variables
variable "environment" {
  description = "Environment name"
  type        = string
}

variable "s3_bucket_arn" {
  description = "S3 bucket ARN for data lake"
  type        = string
}

variable "snowflake_external_id" {
  description = "External ID for Snowflake IAM role trust"
  type        = string
}

variable "snowflake_aws_account_id" {
  description = "Snowflake's AWS account ID"
  type        = string
  default     = ""  # Empty by default - will be filled after creating storage integration
}

locals {
  # Use provided account ID if available, otherwise use wildcard
  snowflake_principal = var.snowflake_aws_account_id != "" ? {
    AWS = "arn:aws:iam::${var.snowflake_aws_account_id}:root"
  } : {
    AWS = "*"  # Temporary: allows any AWS account
  }
  
  # Warning flag
  using_wildcard = var.snowflake_aws_account_id == ""
}

# ---------------------------------------------------------------- #
#                        Snowflake IAM Role                        #
# ---------------------------------------------------------------- #

# IAM Role for Snowflake to access S3
resource "aws_iam_role" "snowflake" {
  name = "${var.environment}-snowflake-s3-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = local.snowflake_principal
        Action    = "sts:AssumeRole"
        Condition = var.snowflake_aws_account_id != "" ? {
          StringEquals = {
            "sts:ExternalId" = var.snowflake_external_id
          }
        } : {}  # No condition for wildcard
      }
    ]
  })

  tags = {
    Name        = "${var.environment}-snowflake-role"
    Environment = var.environment
    Warning     = local.using_wildcard ? "WILDCARD_PRINCIPAL - Update with Snowflake account ID!" : "Locked to Snowflake account"
  }
}

# IAM Policy for Snowflake Role
resource "aws_iam_role_policy" "snowflake_s3_access" {
  name = "${var.environment}-snowflake-s3-policy"
  role = aws_iam_role.snowflake.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:GetObjectVersion",
          "s3:ListBucket",
          "s3:GetBucketLocation"
        ]
        Resource = [
          var.s3_bucket_arn,
          "${var.s3_bucket_arn}/*"
        ]
      }
    ]
  })
}

# ---------------------------------------------------------------- #
#                Airflow IAM Role (for EC2 or ECS)                 #
# ---------------------------------------------------------------- #

# IAM Role for Airflow
resource "aws_iam_role" "airflow" {
  name = "${var.environment}-airflow-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name        = "${var.environment}-airflow-role"
    Environment = var.environment
  }
}

# IAM Policy for Airflow
resource "aws_iam_role_policy" "airflow_s3_access" {
  name = "${var.environment}-airflow-s3-policy"
  role = aws_iam_role.airflow.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          var.s3_bucket_arn,
          "${var.s3_bucket_arn}/*"
        ]
      }
    ]
  })
}

# Instance Profile for Airflow EC2
resource "aws_iam_instance_profile" "airflow" {
  name = "${var.environment}-airflow-instance-profile"
  role = aws_iam_role.airflow.name
}

# ---------------------------------------------------------------- #
#                Airbyte IAM User (for S3 access)                  #
# ---------------------------------------------------------------- #

# IAM User for Airbyte
resource "aws_iam_user" "airbyte" {
  name = "${var.environment}-airbyte-s3-user"

  tags = {
    Name        = "${var.environment}-airbyte-user"
    Environment = var.environment
    Purpose     = "Airbyte S3 writes"
  }
}

# IAM Policy for Airbyte User
resource "aws_iam_user_policy" "airbyte_s3_access" {
  name = "${var.environment}-airbyte-s3-policy"
  user = aws_iam_user.airbyte.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl",
          "s3:GetObject",
          "s3:GetObjectVersion",
          "s3:DeleteObject",
          "s3:ListBucket",
          "s3:GetBucketLocation"
        ]
        Resource = [
          var.s3_bucket_arn,
          "${var.s3_bucket_arn}/*"
        ]
      }
    ]
  })
}

# Access keys for Airbyte (stored in Terraform state)
resource "aws_iam_access_key" "airbyte" {
  user = aws_iam_user.airbyte.name
}

# Outputs
output "snowflake_role_arn" {
  description = "Snowflake IAM role ARN"
  value       = aws_iam_role.snowflake.arn
}

output "airflow_role_arn" {
  description = "Airflow IAM role ARN"
  value       = aws_iam_role.airflow.arn
}

output "airflow_instance_profile_name" {
  description = "Airflow instance profile name"
  value       = aws_iam_instance_profile.airflow.name
}

output "airbyte_user_name" {
  description = "Airbyte IAM user name"
  value       = aws_iam_user.airbyte.name
}

output "airbyte_access_key_id" {
  description = "Airbyte AWS access key ID"
  value       = aws_iam_access_key.airbyte.id
  sensitive   = false
}

output "airbyte_secret_access_key" {
  description = "Airbyte AWS secret access key"
  value       = aws_iam_access_key.airbyte.secret
  sensitive   = true
}

output "snowflake_setup_warning" {
  value = local.using_wildcard ? "WARNING: Using wildcard principal. Create storage integration..." : "Snowflake IAM role properly configured."
}