# Cloud Analytics Platform

**A complete reference implementation of a modern data stack**

---

## What is This Project?

This is an end-to-end project that demonstrates how real companies process data at scale.
It's designed as a learning project and as a template for a quick start.
Uses data from Microsoft Northwind database as an example.

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────┐
│                       INFRASTRUCTURE AS CODE                        │
│─────────────────────────────────────────────────────────────────────│        
│        Terraform modules: VPC · S3 · IAM · Snowflake · Airbyte      │
│            Remote state (S3 + DynamoDB) · CI/CD pipelines           │
└─────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│                         ORCHESTRATION LAYER                         │
│─────────────────────────────────────────────────────────────────────│
│                        Apache Airflow (DAGs)                        │
│                 Triggers & monitors all stages below                │
└───────────────┬────────────────────────────────┬────────────────────┘
                │                                │
                ▼                                ▼
       ┌────────────────────┐         ┌──────────────────────┐
       │   DATA INGESTION   │         │    EVENT INGESTION   │
       │────────────────────│         │──────────────────────│
       │  ┌──────────────┐  │         │  ┌────────────────┐  │
       │  │   Airbyte    │  │         │  │    Snowplow    │  │
       │  │ (structured) │  │         │  │  (behavioral)  │  │
       │  └──────┬───────┘  │         │  └────────┬───────┘  │
       └─────────┼──────────┘         └───────────┼──────────┘
                 │                                │
                 ▼                                ▼
       ┌─────────────────────────────────────────────────────┐ 
       │                   DATA LAKE (S3)                    │
       │─────────────────────────────────────────────────────│
       │       raw/airbyte/      │       raw/snowplow/       │
       │─────────────────────────────────────────────────────│       
       │ Partitioned, Immutable, append-only, Parquet + JSON │
       └─────────────────────────┬───────────────────────────┘
                                 │
                                 ▼
       ┌─────────────────────────────────────────────────────┐
       │                SNOWFLAKE WAREHOUSE                  │
       │─────────────────────────────────────────────────────│
       │ ┌────────────┐  ┌────────────┐  ┌────────────────┐  │
       │ │   RAW DB   │  │ STAGING DB │  │  ANALYTICS DB  │  │
       │ │ (external) │──│   (dbt)    │──│  (dbt marts)   │  │
       │ └────────────┘  └────────────┘  └────────────────┘  │
       └─────────────────────────┬───────────────────────────┘
                                 │
                                 ▼
       ┌─────────────────────────────────────────────────────┐
       │                 ANALYTICS & SERVING                 │
       │─────────────────────────────────────────────────────│
       │   ┌─────────────────────────────────────────────┐   │
       │   │      Looker + LookML  (Semantic Layer)      │   │
       │   │    Governed metrics · Dashboards · KPIs     │   │
       │   └─────────────────────────────────────────────┘   │
       └─────────────────────────────────────────────────────┘
```

---

## Project Structure

```
analytics-platform/
├── terraform/           # Infrastructure as Code
│   ├── modules/         # Reusable infrastructure components
│   └── envs/            # Environment configs (dev, prod)
│
├── airflow/             # Orchestration
│   └── dags/            # Pipeline definitions
│
├── airbyte/             # Structured data ingestion
│   └── sources/         # Connector configurations
│
├── snowplow/            # Behavioral event tracking
│   ├── schemas/         # Event validation schemas
│   └── mock-events.json # Example events for testing
│
├── dbt/                 # Transformation layer
│   ├── models/
│   │   ├── sources/     # Raw table definitions
│   │   ├── staging/     # Cleaned, typed, 1:1 with sources
│   │   └── marts/       # Business-ready fact & dimension tables
│   ├── tests/           # Data quality tests
│   └── macros/          # Reusable SQL functions
│
├── looker/              # Semantic layer & BI
│   └── *.view.lkml      # View definitions
│
├── mock-data/           # Sample CSV files
│
└── .github/workflows/   # CI/CD automation
```

---

## The Example Dataset

A classic e-commerce schema with:
- **Customers:** Who's buying
- **Employees:** Who's selling
- **Products:** What's being sold
- **Orders:** Purchase transactions
- **Categories & Suppliers:** Product organization

---

## Quick Start

### 1. Prerequisites
- AWS account
- Snowflake trial account
- Terraform, Python, Docker installed

### 2. Setup
```bash
# 1. Provision infrastructure
cd terraform
terraform init
terraform plan -var-file=envs/dev.tfvars  # or prod.tfvars in production
terraform apply -var-file=envs/dev.tfvars # or prod.tfvars in production

# 2. Load mock data to S3
cd ../mock-data
aws s3 cp . s3://BUCKET_NAME/raw/PROJECT_NAME/

# 3. Run dbt transformations
cd ../dbt
dbt deps                    # Install packages
dbt debug                   # Test connection
dbt run --select staging    # Clean raw data
dbt run --select marts      # Build dimensions/facts
dbt test                    # Validate data quality

# 4. Explore results in Looker or Snowflake
```

## License

MIT License - feel free to use this for learning or as a base for real projects.
