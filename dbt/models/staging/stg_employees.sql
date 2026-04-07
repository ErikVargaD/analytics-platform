-- # ---------------------------------------------------------------- #
--  Employee data with manager names and calculated fields
-- # ---------------------------------------------------------------- #

{{
  config(
    materialized='view',
    tags=['staging', 'ecommerce']
  )
}}

WITH raw AS (
    SELECT * FROM {{ source('ecommerce', 'employees') }}
),

cleaned AS (
    SELECT
        -- IDs
        employee_id,
        reports_to,
        -- Name
        TRIM(first_name) AS first_name,
        TRIM(last_name) AS last_name,
        TRIM(first_name) || ' ' || TRIM(last_name) AS full_name,
        -- Job info
        TRIM(title) AS title,
        birth_date::DATE AS birth_date,
        hire_date::DATE AS hire_date,
        salary::INTEGER AS salary,
        -- Address
        TRIM(address) AS address,
        TRIM(city) AS city,
        TRIM(region) AS region,
        TRIM(postal_code) AS postal_code,
        UPPER(TRIM(country)) AS country,
        TRIM(phone) AS phone,
        -- Calculated fields
        DATEDIFF('year', hire_date::DATE, CURRENT_DATE()) AS years_of_service,
        DATEDIFF('year', birth_date::DATE, CURRENT_DATE()) AS age
    FROM raw
),

-- Self-join to get manager names
cleaned_with_manager AS (
    SELECT
        e.*,
        m.full_name AS manager_name,
        m.title AS manager_title
    FROM cleaned e
    LEFT JOIN cleaned m ON e.reports_to = m.employee_id
)

SELECT * FROM cleaned_with_manager
