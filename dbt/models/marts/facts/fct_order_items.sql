-- # ---------------------------------------------------------------- #
--  Order line item grain fact table with denormalized dimensions
--  This is the MAIN fact table - joins 5 staging tables
-- # ---------------------------------------------------------------- #

{{
  config(
    materialized='table',
    tags=['mart', 'fact']
  )
}}

WITH order_details AS (
    SELECT * FROM {{ ref('stg_order_details') }}
),

orders AS (
    SELECT * FROM {{ ref('stg_orders') }}
),

products AS (
    SELECT * FROM {{ ref('stg_products') }}
),

customers AS (
    SELECT * FROM {{ ref('stg_customers') }}
),

employees AS (
    SELECT * FROM {{ ref('stg_employees') }}
),

final AS (
    SELECT
        -- Surrogate key
        od.line_item_key,
        
        -- Foreign keys to dimensions
        od.order_id,
        od.product_id,
        o.customer_id,
        o.employee_id,
        TO_NUMBER(TO_CHAR(o.order_date, 'YYYYMMDD')) AS order_date_key,
        
        -- Dates
        o.order_date,
        o.required_date,
        o.shipped_date,
        
        -- Denormalized customer attributes (for BI performance)
        c.company_name AS customer_name,
        c.city AS customer_city,
        c.country AS customer_country,
        
        -- Denormalized product attributes
        p.product_name,
        p.category_name,
        p.supplier_name,
        p.stock_status AS product_stock_status,
        
        -- Denormalized employee attributes
        e.full_name AS employee_name,
        e.title AS employee_title,
        
        -- Line item metrics
        od.quantity,
        od.unit_price,
        od.line_total,
        
        -- Order-level metrics (denormalized)
        o.days_to_ship,
        o.days_early_late,
        o.is_on_time,
        o.is_shipped,
        
        -- Calculated metrics
        p.unit_price AS current_product_price,
        od.unit_price - p.unit_price AS price_variance,
        
        -- Flags
        CASE 
            WHEN od.unit_price < p.unit_price THEN 1 
            ELSE 0 
        END AS was_discounted,
        
        CASE 
            WHEN o.delivery_status = 'On Time' THEN 1
            ELSE 0
        END AS on_time_delivery_flag,
        
        -- Revenue attribution
        od.line_total AS revenue,
        
        -- Date parts for easy filtering
        YEAR(o.order_date) AS order_year,
        QUARTER(o.order_date) AS order_quarter,
        MONTH(o.order_date) AS order_month,
        WEEK(o.order_date) AS order_week,
        DAYOFWEEK(o.order_date) AS order_day_of_week
        
    FROM order_details od
    INNER JOIN orders o ON od.order_id = o.order_id
    INNER JOIN products p ON od.product_id = p.product_id
    LEFT JOIN customers c ON o.customer_id = c.customer_id
    LEFT JOIN employees e ON o.employee_id = e.employee_id
)

SELECT * FROM final
