-- # ---------------------------------------------------------------- #
--  Product data with category and supplier names for context
-- # ---------------------------------------------------------------- #

{{
  config(
    materialized='view',
    tags=['staging', 'ecommerce']
  )
}}

WITH raw AS (
    SELECT * FROM {{ source('ecommerce', 'products') }}
),

categories AS (
    SELECT * FROM {{ ref('stg_categories') }}
),

suppliers AS (
    SELECT * FROM {{ ref('stg_suppliers') }}
),

cleaned AS (
    SELECT
        p.product_id,
        TRIM(p.product_name) AS product_name,
        p.supplier_id,
        p.category_id,
        p.unit_price::DECIMAL(10,2) AS unit_price,
        p.units_in_stock::INTEGER AS units_in_stock,
        -- Category and supplier names
        c.category_name,
        s.company_name AS supplier_name,
        -- Stock status flag
        CASE 
            WHEN p.units_in_stock = 0 THEN 'Out of Stock'
            WHEN p.units_in_stock < 10 THEN 'Low Stock'
            ELSE 'In Stock'
        END AS stock_status
    FROM raw p
    LEFT JOIN categories c ON p.category_id = c.category_id
    LEFT JOIN suppliers s ON p.supplier_id = s.supplier_id
)

SELECT * FROM cleaned
