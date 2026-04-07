-- # ---------------------------------------------------------------- #
--  Order items with calculated line totals
-- # ---------------------------------------------------------------- #

{{
  config(
    materialized='view',
    tags=['staging', 'ecommerce']
  )
}}

WITH raw AS (
    SELECT * FROM {{ source('ecommerce', 'order_details') }}
),

cleaned AS (
    SELECT
        order_id,
        product_id,
        unit_price::DECIMAL(10,2) AS unit_price,
        quantity::INTEGER AS quantity,
        -- Calculated line total
        (quantity * unit_price)::DECIMAL(12,2) AS line_total,
        -- Composite key for uniqueness
        {{ dbt_utils.generate_surrogate_key(['order_id', 'product_id']) }} AS line_item_key
    FROM raw
)

SELECT * FROM cleaned
