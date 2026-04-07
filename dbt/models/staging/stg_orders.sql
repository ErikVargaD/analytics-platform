-- # ---------------------------------------------------------------- #
--  Order data with calculated delivery metrics
-- # ---------------------------------------------------------------- #

{{
  config(
    materialized='view',
    tags=['staging', 'ecommerce']
  )
}}

WITH raw AS (
    SELECT * FROM {{ source('ecommerce', 'orders') }}
),

cleaned AS (
    SELECT
        order_id,
        TRIM(customer_id) AS customer_id,
        employee_id,
        -- Dates
        order_date::DATE AS order_date,
        required_date::DATE AS required_date,
        shipped_date::DATE AS shipped_date,
        -- Shipping address
        TRIM(ship_address) AS ship_address,
        TRIM(ship_postal_code) AS ship_postal_code,
        -- Calculated metrics
        DATEDIFF('day', order_date::DATE, shipped_date::DATE) AS days_to_ship,
        DATEDIFF('day', shipped_date::DATE, required_date::DATE) AS days_early_late,
        -- Status flags
        CASE 
            WHEN shipped_date IS NULL THEN 'Not Shipped'
            WHEN shipped_date <= required_date THEN 'On Time'
            ELSE 'Late'
        END AS delivery_status,
        CASE 
            WHEN shipped_date IS NOT NULL AND shipped_date <= required_date THEN 1
            ELSE 0
        END AS is_on_time,
        CASE 
            WHEN shipped_date IS NOT NULL THEN 1
            ELSE 0
        END AS is_shipped
    FROM raw
)

SELECT * FROM cleaned
