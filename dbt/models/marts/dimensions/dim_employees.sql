-- # ---------------------------------------------------------------- #
--  Employee dimension with manager hierarchy
-- # ---------------------------------------------------------------- #

{{
  config(
    materialized='table',
    tags=['mart', 'dimension']
  )
}}

WITH employees AS (
    SELECT * FROM {{ ref('stg_employees') }}
),

final AS (
    SELECT
        -- Employee identifiers
        employee_id,
        full_name,
        first_name,
        last_name,
        -- Job info
        title,
        hire_date,
        years_of_service,
        salary,
        -- Manager relationship
        reports_to AS manager_id,
        manager_name,
        manager_title,
        -- Demographics
        birth_date,
        age,
        -- Location
        city,
        region,
        postal_code,
        country,
        phone,
        -- Derived attributes
        CASE 
            WHEN reports_to IS NULL THEN 'Executive'
            WHEN title LIKE '%Manager%' THEN 'Manager'
            WHEN title LIKE '%Coordinator%' THEN 'Support'
            ELSE 'Individual Contributor'
        END AS employee_level,
        CASE
            WHEN years_of_service < 1 THEN 'New Hire'
            WHEN years_of_service < 3 THEN 'Junior'
            WHEN years_of_service < 5 THEN 'Mid-Level'
            ELSE 'Senior'
        END AS tenure_band
    FROM employees
)

SELECT * FROM final
