-- # ---------------------------------------------------------------- #                
--  Customer dimension with calculated lifetime value and segments   
-- # ---------------------------------------------------------------- #

{{
  config(
    materialized='table',
    tags=['mart', 'dimension']
  )
}}

WITH customers AS (
    SELECT * FROM {{ ref('stg_customers') }}
),

-- Aggregate order-level metrics per customer
order_stats AS (
    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(order_total) AS lifetime_value,
        MIN(order_date) AS first_order_date,
        MAX(order_date) AS last_order_date,
        AVG(order_total) AS avg_order_value,
        AVG(days_to_ship) AS avg_delivery_time,
        SUM(is_on_time)::FLOAT / NULLIF(COUNT(*), 0) * 100 AS on_time_pct
    FROM {{ ref('fct_orders') }}
    GROUP BY 1
),

final AS (
    SELECT
        -- Customer attributes
        c.customer_id,
        c.company_name,
        c.contact_name,
        c.city,
        c.region,
        c.postal_code,
        c.country,
        c.phone,
        -- Order-derived metrics
        COALESCE(os.total_orders, 0) AS total_orders,
        COALESCE(os.lifetime_value, 0) AS lifetime_value,
        COALESCE(os.avg_order_value, 0) AS avg_order_value,
        COALESCE(os.avg_delivery_time, 0) AS avg_delivery_time,
        COALESCE(os.on_time_pct, 0) AS on_time_delivery_pct,
        os.first_order_date,
        os.last_order_date,
        -- Recency (days since last order)
        CASE 
            WHEN os.last_order_date IS NOT NULL 
            THEN DATEDIFF('day', os.last_order_date, CURRENT_DATE())
            ELSE NULL
        END AS days_since_last_order,
        -- Customer segmentation
        CASE
            WHEN os.lifetime_value IS NULL THEN 'Prospect'
            WHEN os.lifetime_value < 100 THEN 'Low Value'
            WHEN os.lifetime_value < 500 THEN 'Mid Value'
            WHEN os.lifetime_value < 1000 THEN 'High Value'
            ELSE 'VIP'
        END AS customer_segment,
        -- Activity status
        CASE
            WHEN os.last_order_date IS NULL THEN 'Never Ordered'
            WHEN DATEDIFF('day', os.last_order_date, CURRENT_DATE()) > 180 THEN 'Churned'
            WHEN DATEDIFF('day', os.last_order_date, CURRENT_DATE()) > 90 THEN 'At Risk'
            ELSE 'Active'
        END AS activity_status
    FROM customers c
    LEFT JOIN order_stats os ON c.customer_id = os.customer_id
)

SELECT * FROM final
