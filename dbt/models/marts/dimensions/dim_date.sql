-- # ---------------------------------------------------------------- #
--  Calendar dimension table
-- # ---------------------------------------------------------------- #

{{
  config(
    materialized='table',
    tags=['mart', 'dimension']
  )
}}

-- Get the date range from fact tables
{% set date_range = get_date_range_from_facts() %}
{% set start_date = date_range.min_date %}
{% set end_date = date_range.max_date %}

WITH date_range AS (
    {{ dbt_utils.date_range(
        datepart="day",
        start_date="cast('" ~ start_date ~ "' as date)",
        end_date="cast('" ~ end_date ~ "' as date)"
    ) }}
),

final AS (
    SELECT
        -- Date key (YYYYMMDD format)
        TO_NUMBER(TO_CHAR(date_day, 'YYYYMMDD')) AS date_key,
        -- Full date
        date_day AS full_date,
        -- Date components
        YEAR(date_day) AS year,
        QUARTER(date_day) AS quarter,
        MONTH(date_day) AS month,
        WEEK(date_day) AS week_of_year,
        DAYOFWEEK(date_day) AS day_of_week,
        DAYOFMONTH(date_day) AS day_of_month,
        DAYOFYEAR(date_day) AS day_of_year,
        -- Text representations
        TO_CHAR(date_day, 'YYYY-MM') AS year_month,
        TO_CHAR(date_day, 'YYYY-Q') AS year_quarter,
        TO_CHAR(date_day, 'MON') AS month_name_short,
        TO_CHAR(date_day, 'MONTH') AS month_name_long,
        TO_CHAR(date_day, 'DY') AS day_name_short,
        TO_CHAR(date_day, 'DAY') AS day_name_long,
        -- Fiscal period (assuming fiscal year is calendar year)
        YEAR(date_day) AS fiscal_year,
        QUARTER(date_day) AS fiscal_quarter,
        -- Flags
        CASE WHEN DAYOFWEEK(date_day) IN (0, 6) THEN 1 ELSE 0 END AS is_weekend,
        CASE WHEN DAY(date_day) = 1 THEN 1 ELSE 0 END AS is_month_start,
        CASE WHEN DAY(LAST_DAY(date_day)) = DAY(date_day) THEN 1 ELSE 0 END AS is_month_end,
        -- Relative dates
        CASE WHEN date_day = CURRENT_DATE() THEN 1 ELSE 0 END AS is_today,
        CASE WHEN date_day = DATEADD('day', -1, CURRENT_DATE()) THEN 1 ELSE 0 END AS is_yesterday,
        CASE WHEN WEEK(date_day) = WEEK(CURRENT_DATE()) THEN 1 ELSE 0 END AS is_current_week,
        CASE WHEN MONTH(date_day) = MONTH(CURRENT_DATE()) AND YEAR(date_day) = YEAR(CURRENT_DATE()) THEN 1 ELSE 0 END AS is_current_month
    FROM date_range
)

SELECT * FROM final
