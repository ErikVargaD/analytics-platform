-- # ---------------------------------------------------------------- #
--  Cleaned supplier data
-- # ---------------------------------------------------------------- #

{{
  config(
    materialized='view',
    tags=['staging', 'ecommerce']
  )
}}

WITH raw AS (
    SELECT * FROM {{ source('ecommerce', 'suppliers') }}
),

cleaned AS (
    SELECT
        supplier_id,
        TRIM(company_name) AS company_name,
        TRIM(contact_name) AS contact_name,
        TRIM(address) AS address,
        TRIM(city) AS city,
        TRIM(region) AS region,
        TRIM(postal_code) AS postal_code,
        UPPER(TRIM(country)) AS country,
        TRIM(phone) AS phone
    FROM raw
)

SELECT * FROM cleaned
