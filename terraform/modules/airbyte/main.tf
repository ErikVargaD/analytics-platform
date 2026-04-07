# ---------------------------------------------------------------------- #
# Airbyte Module (Optional for testing)                                  #
# Configure Airbyte sources, destinations, and connections via Terraform #
# ---------------------------------------------------------------------- #
#                                                                        #
# To use this module:                                                    #
#  1. Deploy Airbyte first: abctl local install                          #
#  2. Run: terraform apply -var-file=envs/dev.tfvars (or prod.tfvars)    #
# ---------------------------------------------------------------------- #

terraform {
  required_providers {
    airbyte = {
      source  = "airbytehq/airbyte"
      version = "~> 0.4"
    }
  }
}

# Variables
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

variable "s3_bucket_name" {
  description = "S3 bucket name for destination"
  type        = string
}

variable "aws_access_key_id" {
  description = "AWS access key for Airbyte to write to S3"
  type        = string
  sensitive   = true
}

variable "aws_secret_access_key" {
  description = "AWS secret access key"
  type        = string
  sensitive   = true
}

variable "postgres_host" {
  description = "PostgreSQL host"
  type        = string
  default     = ""
}

variable "postgres_database" {
  description = "PostgreSQL database name"
  type        = string
  default     = "ecommerce"
}

variable "postgres_user" {
  description = "PostgreSQL username"
  type        = string
  default     = ""
}

variable "postgres_password" {
  description = "PostgreSQL password"
  type        = string
  sensitive   = true
  default     = ""
}

data "airbyte_workspace" "default" {
  workspace_id = var.airbyte_workspace_id != "" ? var.airbyte_workspace_id : null
}

locals {
  workspace_id = var.airbyte_workspace_id != "" ? var.airbyte_workspace_id : try(data.airbyte_workspace.default.workspace_id, "")
}


# ---------------------------------------------------------------- #
#                     Provider Configuration                       #
# ---------------------------------------------------------------- #

provider "airbyte" {
  server_url = var.airbyte_server_url
  # If using authentication (production)
  # username = var.airbyte_username
  # password = var.airbyte_password
}

# ---------------------------------------------------------------- #
#                          S3 Destination                          #
# ---------------------------------------------------------------- #

resource "airbyte_destination_s3" "data_lake" {
  name = "Data Lake S3"
  workspace_id = local.workspace_id
  configuration = {
    s3_bucket_name   = var.s3_bucket_name
    s3_bucket_path   = "raw/ecommerce"
    s3_bucket_region = "eu-west-3"
    
    # Use IAM role in production, access keys for local testing
    access_key_id     = var.aws_access_key_id
    secret_access_key = var.aws_secret_access_key
    
    format = {
      format_type       = "Parquet"
      compression_codec = "SNAPPY"
    }
    
    file_name_pattern = "{date}_{timestamp}_{part_number}"
  }
}

# ---------------------------------------------------------------- #
#                        PostgreSQL Source                         #
# ---------------------------------------------------------------- #

resource "airbyte_source_postgres" "ecommerce" {
  count = var.postgres_host != "" ? 1 : 0
  
  name = "ecommerce PostgreSQL"
  workspace_id = local.workspace_id
  
  configuration = {
    host     = var.postgres_host
    port     = 5432
    database = var.postgres_database
    username = var.postgres_user
    password = var.postgres_password
    
    ssl_mode = {
      mode = "require"
    }

    replication_method = {
      method = "Standard"  # or "CDC" for change data capture
    }

    schemas = ["public"]
  }
}

# ---------------------------------------------------------------- #
#                   Connection (PostgreSQL -> S3)                  # 
# ---------------------------------------------------------------- #

resource "airbyte_connection" "ecommerce_to_s3" {
  count = var.postgres_host != "" ? 1 : 0
  
  name = "ecommerce to Data Lake"
  
  source_id      = airbyte_source_postgres.ecommerce[0].source_id
  destination_id = airbyte_destination_s3.data_lake.destination_id
  
  schedule = {
    schedule_type   = "cron"
    cron_expression = "0 2 * * *"  # Daily at 2 AM
  }
  
  # Stream configurations (table-by-table sync settings)
  configurations = {
    streams = [
      {
        name      = "customers"
        sync_mode = "full_refresh_overwrite"
      },
      {
        name      = "employees"
        sync_mode = "full_refresh_overwrite"
      },
      {
        name      = "categories"
        sync_mode = "full_refresh_overwrite"
      },
      {
        name      = "suppliers"
        sync_mode = "full_refresh_overwrite"
      },
      {
        name      = "products"
        sync_mode = "full_refresh_overwrite"
      },
      {
        name         = "orders"
        sync_mode    = "incremental"
        cursor_field = ["order_date"]
      },
      {
        name         = "order_details"
        sync_mode    = "incremental"
        cursor_field = ["order_id"]
      }
    ]
  }
  
  namespace_definition = "source"
  namespace_format     = "ecommerce"
}

# ---------------------------------------------------------------- #
#                             Outputs                              #
# ---------------------------------------------------------------- #

output "destination_id" {
  description = "Airbyte destination ID"
  value       = airbyte_destination_s3.data_lake.destination_id
}

output "source_id" {
  description = "Airbyte source ID (if PostgreSQL configured)"
  value       = var.postgres_host != "" ? airbyte_source_postgres.ecommerce[0].source_id : null
}

output "connection_id" {
  description = "Airbyte connection ID (if configured)"
  value       = var.postgres_host != "" ? airbyte_connection.ecommerce_to_s3[0].connection_id : null
}
