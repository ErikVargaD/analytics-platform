-- # ---------------------------------------------------------------- #
--  Product dimension with category and supplier context
-- # ---------------------------------------------------------------- #

{{
  config(
    materialized='table',
    tags=['mart', 'dimension']
  )
}}

WITH products AS (
    SELECT * FROM {{ ref('stg_products') }}
),

categories AS (
    SELECT * FROM {{ ref('stg_categories') }}
),

suppliers AS (
    SELECT * FROM {{ ref('stg_suppliers') }}
),

final AS (
    SELECT
        -- Product identifiers
        p.product_id,
        p.product_name,
        -- Category details
        p.category_id,
        c.category_name,
        c.description AS category_description,
        -- Supplier details
        p.supplier_id,
        s.company_name AS supplier_name,
        s.city AS supplier_city,
        s.country AS supplier_country,
        -- Product attributes
        p.unit_price,
        p.units_in_stock,
        p.stock_status,
        -- Calculated fields
        CASE 
            WHEN p.units_in_stock = 0 THEN 0
            ELSE 1
        END AS is_available
    FROM products p
    LEFT JOIN categories c ON p.category_id = c.category_id
    LEFT JOIN suppliers s ON p.supplier_id = s.supplier_id
)

SELECT * FROM final
