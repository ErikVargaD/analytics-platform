-- # ---------------------------------------------------------------- #
--  Order-level fact table with aggregated line items
-- # ---------------------------------------------------------------- #

{{
  config(
    materialized='table',
    tags=['mart', 'fact']
  )
}}

WITH orders AS (
    SELECT * FROM {{ ref('stg_orders') }}
),

order_details AS (
    SELECT * FROM {{ ref('stg_order_details') }}
),

-- Aggregate line items to order level
order_totals AS (
    SELECT
        order_id,
        COUNT(*) AS line_item_count,
        SUM(line_total) AS order_total,
        SUM(quantity) AS total_quantity
    FROM order_details
    GROUP BY 1
),

final AS (
    SELECT
        -- Order identifiers
        o.order_id,
        o.customer_id,
        o.employee_id,
        -- Dates
        o.order_date,
        o.required_date,
        o.shipped_date,
        -- Delivery metrics
        o.days_to_ship,
        o.days_early_late,
        o.delivery_status,
        o.is_on_time,
        o.is_shipped,
        -- Order totals
        COALESCE(ot.line_item_count, 0) AS line_item_count,
        COALESCE(ot.order_total, 0) AS order_total,
        COALESCE(ot.total_quantity, 0) AS total_quantity,
        -- Average unit price (total / quantity)
        CASE 
            WHEN ot.total_quantity > 0 
            THEN ot.order_total / ot.total_quantity 
            ELSE 0 
        END AS avg_unit_price
    FROM orders o
    LEFT JOIN order_totals ot ON o.order_id = ot.order_id
)

SELECT * FROM final
