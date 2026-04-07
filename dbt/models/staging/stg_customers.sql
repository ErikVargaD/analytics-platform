-- # ---------------------------------------------------------------- #
--  Cleaned customer data with standardized formatting
-- # ---------------------------------------------------------------- #

{{
  config(
    materialized='view',
    tags=['staging', 'ecommerce']
  )
}}

WITH raw AS (
    SELECT * FROM {{ source('ecommerce', 'customers') }}
),

cleaned AS (
    SELECT
        -- IDs
        TRIM(customer_id) AS customer_id,
        -- Company info
        TRIM(company_name) AS company_name,
        TRIM(contact_name) AS contact_name,
        -- Address
        TRIM(address) AS address,
        TRIM(city) AS city,
        TRIM(region) AS region,
        TRIM(postal_code) AS postal_code,
        UPPER(TRIM(country)) AS country,
        -- Contact
        TRIM(phone) AS phone
        
    FROM raw
)

SELECT * FROM cleaned
