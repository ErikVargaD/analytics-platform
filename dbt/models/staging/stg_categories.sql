-- # ---------------------------------------------------------------- #
--  Cleaned product categories
-- # ---------------------------------------------------------------- #

{{
  config(
    materialized='view',
    tags=['staging', 'ecommerce']
  )
}}

WITH raw AS (
    SELECT * FROM {{ source('ecommerce', 'categories') }}
),

cleaned AS (
    SELECT
        category_id,
        TRIM(category_name) AS category_name,
        TRIM(description) AS description
    FROM raw
)

SELECT * FROM cleaned
