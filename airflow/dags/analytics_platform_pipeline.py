# ------------------------------------------------------------------------------ #
#                   Airflow DAG: Analytics Platform Pipeline                     #                          
#          Orchestrates the complete data pipeline from ingestion to BI          #
# ------------------------------------------------------------------------------ #

from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.operators.python import PythonOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from airflow.providers.amazon.aws.operators.s3 import S3CreateObjectOperator
from airflow.utils.task_group import TaskGroup

# Default arguments for all tasks
default_args = {
    'owner': 'data-engineering',
    'depends_on_past': False,
    'email_on_failure': True,
    'email_on_retry': False,
    'retries': 2,
    'retry_delay': timedelta(minutes=5),
}

# DAG definition
with DAG(
    'analytics_platform_pipeline',
    default_args=default_args,
    description='End-to-end analytics pipeline for E-Commerce data',
    schedule_interval='@daily',
    start_date=datetime(2026, 3, 1),
    catchup=False,
    tags=['analytics', 'ecommerce', 'development'],
) as dag:

    # ------------------------------------------------------------------------------ #
    #                           TASK GROUP: Data Ingestion                           #
    # ------------------------------------------------------------------------------ #
    with TaskGroup('ingestion', tooltip='Load data from sources to S3') as ingestion:
        
        # Upload CSV files to S3 (in production, this would be Airbyte)
        upload_customers = BashOperator(
            task_id='upload_customers_to_s3',
            bash_command="""
                aws s3 cp /path/to/mock-data/customers.csv \
                s3://{{ var.value.s3_data_lake_bucket }}/raw/ecommerce/customers/customers.csv
            """,
        )
        
        upload_employees = BashOperator(
            task_id='upload_employees_to_s3',
            bash_command="""
                aws s3 cp /path/to/mock-data/employees.csv \
                s3://{{ var.value.s3_data_lake_bucket }}/raw/ecommerce/employees/employees.csv
            """,
        )
        
        upload_categories = BashOperator(
            task_id='upload_categories_to_s3',
            bash_command="""
                aws s3 cp /path/to/mock-data/categories.csv \
                s3://{{ var.value.s3_data_lake_bucket }}/raw/ecommerce/categories/categories.csv
            """,
        )
        
        upload_suppliers = BashOperator(
            task_id='upload_suppliers_to_s3',
            bash_command="""
                aws s3 cp /path/to/mock-data/suppliers.csv \
                s3://{{ var.value.s3_data_lake_bucket }}/raw/ecommerce/suppliers/suppliers.csv
            """,
        )
        
        upload_products = BashOperator(
            task_id='upload_products_to_s3',
            bash_command="""
                aws s3 cp /path/to/mock-data/products.csv \
                s3://{{ var.value.s3_data_lake_bucket }}/raw/ecommerce/products/products.csv
            """,
        )
        
        upload_orders = BashOperator(
            task_id='upload_orders_to_s3',
            bash_command="""
                aws s3 cp /path/to/mock-data/orders.csv \
                s3://{{ var.value.s3_data_lake_bucket }}/raw/ecommerce/orders/orders.csv
            """,
        )
        
        upload_order_details = BashOperator(
            task_id='upload_order_details_to_s3',
            bash_command="""
                aws s3 cp /path/to/mock-data/order_details.csv \
                s3://{{ var.value.s3_data_lake_bucket }}/raw/ecommerce/order_details/order_details.csv
            """,
        )
        
        upload_snowplow_events = BashOperator(
            task_id='upload_snowplow_events',
            bash_command="""
                aws s3 cp /path/to/snowplow/mock-events.json \
                s3://{{ var.value.s3_data_lake_bucket }}/raw/snowplow/events/{{ ds }}/events.json
            """,
        )

    # ------------------------------------------------------------------------------ #
    #                       TASK GROUP: Load to Snowflake RAW                        #
    # ------------------------------------------------------------------------------ #
    with TaskGroup('load_raw', tooltip='COPY data from S3 to Snowflake RAW') as load_raw:
        
        load_customers = SnowflakeOperator(
            task_id='load_customers',
            snowflake_conn_id='snowflake_default',
            sql="""
                COPY INTO {{ var.value.snowflake_raw_db }}.PUBLIC.CUSTOMERS
                FROM @{{ var.value.snowflake_raw_db }}.PUBLIC.S3_STAGE/raw/ecommerce/customers/
                FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"')
                ON_ERROR = 'CONTINUE';
            """,
        )
        
        load_employees = SnowflakeOperator(
            task_id='load_employees',
            snowflake_conn_id='snowflake_default',
            sql="""
                COPY INTO {{ var.value.snowflake_raw_db }}.PUBLIC.EMPLOYEES
                FROM @{{ var.value.snowflake_raw_db }}.PUBLIC.S3_STAGE/raw/ecommerce/employees/
                FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"')
                ON_ERROR = 'CONTINUE';
            """,
        )
        
        load_categories = SnowflakeOperator(
            task_id='load_categories',
            snowflake_conn_id='snowflake_default',
            sql="""
                COPY INTO {{ var.value.snowflake_raw_db }}.PUBLIC.CATEGORIES
                FROM @{{ var.value.snowflake_raw_db }}.PUBLIC.S3_STAGE/raw/ecommerce/categories/
                FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"')
                ON_ERROR = 'CONTINUE';
            """,
        )
        
        load_suppliers = SnowflakeOperator(
            task_id='load_suppliers',
            snowflake_conn_id='snowflake_default',
            sql="""
                COPY INTO {{ var.value.snowflake_raw_db }}.PUBLIC.SUPPLIERS
                FROM @{{ var.value.snowflake_raw_db }}.PUBLIC.S3_STAGE/raw/ecommerce/suppliers/
                FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"')
                ON_ERROR = 'CONTINUE';
            """,
        )
        
        load_products = SnowflakeOperator(
            task_id='load_products',
            snowflake_conn_id='snowflake_default',
            sql="""
                COPY INTO {{ var.value.snowflake_raw_db }}.PUBLIC.PRODUCTS
                FROM @{{ var.value.snowflake_raw_db }}.PUBLIC.S3_STAGE/raw/ecommerce/products/
                FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"')
                ON_ERROR = 'CONTINUE';
            """,
        )
        
        load_orders = SnowflakeOperator(
            task_id='load_orders',
            snowflake_conn_id='snowflake_default',
            sql="""
                COPY INTO {{ var.value.snowflake_raw_db }}.PUBLIC.ORDERS
                FROM @{{ var.value.snowflake_raw_db }}.PUBLIC.S3_STAGE/raw/ecommerce/orders/
                FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"')
                ON_ERROR = 'CONTINUE';
            """,
        )
        
        load_order_details = SnowflakeOperator(
            task_id='load_order_details',
            snowflake_conn_id='snowflake_default',
            sql="""
                COPY INTO {{ var.value.snowflake_raw_db }}.PUBLIC.ORDER_DETAILS
                FROM @{{ var.value.snowflake_raw_db }}.PUBLIC.S3_STAGE/raw/ecommerce/order_details/
                FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"')
                ON_ERROR = 'CONTINUE';
            """,
        )
        
        load_snowplow = SnowflakeOperator(
            task_id='load_snowplow_events',
            snowflake_conn_id='snowflake_default',
            sql="""
                COPY INTO {{ var.value.snowflake_raw_db }}.PUBLIC.SNOWPLOW_EVENTS
                FROM @{{ var.value.snowflake_raw_db }}.PUBLIC.S3_STAGE/raw/snowplow/events/{{ ds }}/
                FILE_FORMAT = (TYPE = JSON)
                ON_ERROR = 'CONTINUE';
            """,
        )

    # ------------------------------------------------------------------------------ #
    #                         TASK GROUP: dbt Transformations                        #
    # ------------------------------------------------------------------------------ #
    with TaskGroup('dbt_transform', tooltip='Run dbt models') as dbt_transform:
        
        # Run dbt sources freshness check
        dbt_source_freshness = BashOperator(
            task_id='check_source_freshness',
            bash_command='cd /path/to/dbt && dbt source freshness',
        )
        
        # Run staging models
        dbt_run_staging = BashOperator(
            task_id='run_staging_models',
            bash_command='cd /path/to/dbt && dbt run --select staging',
        )
        
        # Test staging models
        dbt_test_staging = BashOperator(
            task_id='test_staging_models',
            bash_command='cd /path/to/dbt && dbt test --select staging',
        )
        
        # Run marts (dimensions first, then facts)
        dbt_run_dimensions = BashOperator(
            task_id='run_dimension_models',
            bash_command='cd /path/to/dbt && dbt run --select marts.dimensions',
        )
        
        dbt_run_facts = BashOperator(
            task_id='run_fact_models',
            bash_command='cd /path/to/dbt && dbt run --select marts.facts',
        )
        
        # Test marts
        dbt_test_marts = BashOperator(
            task_id='test_mart_models',
            bash_command='cd /path/to/dbt && dbt test --select marts',
        )
        
        # Generate docs
        dbt_docs = BashOperator(
            task_id='generate_documentation',
            bash_command='cd /path/to/dbt && dbt docs generate',
        )
        
        # Define dependencies within dbt group
        dbt_source_freshness >> dbt_run_staging >> dbt_test_staging
        dbt_test_staging >> dbt_run_dimensions >> dbt_run_facts
        dbt_run_facts >> dbt_test_marts >> dbt_docs

    # ------------------------------------------------------------------------------ #
    #                            TASK: Data Quality Checks                           #
    # ------------------------------------------------------------------------------ #
    data_quality_check = SnowflakeOperator(
        task_id='data_quality_check',
        snowflake_conn_id='snowflake_default',
        sql="""
            -- Check for null revenue
            SELECT COUNT(*) AS null_revenue_count
            FROM {{ var.value.snowflake_analytics_db }}.PUBLIC.FCT_ORDER_ITEMS
            WHERE revenue IS NULL;
            
            -- Check for negative quantities
            SELECT COUNT(*) AS negative_qty_count
            FROM {{ var.value.snowflake_analytics_db }}.PUBLIC.FCT_ORDER_ITEMS
            WHERE quantity < 0;
        """,
    )

    # ------------------------------------------------------------------------------ #
    #                     TASK: Refresh Looker Cache (Optional)                      #
    # ------------------------------------------------------------------------------ #
    refresh_looker = BashOperator(
        task_id='refresh_looker_cache',
        bash_command="""
            curl -X POST https://looker.company.com/api/cache/clear \
            -H "Authorization: Bearer {{ var.value.looker_api_token }}"
        """,
    )

    # ------------------------------------------------------------------------------ #
    #                             Define Pipeline Flow                               #
    # ------------------------------------------------------------------------------ #
    ingestion >> load_raw >> dbt_transform >> data_quality_check >> refresh_looker
