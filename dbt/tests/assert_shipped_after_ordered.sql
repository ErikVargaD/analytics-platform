-- # ---------------------------------------------------------------- #
--  Test: shipped_date must be >= order_date
-- # ---------------------------------------------------------------- #

SELECT
    order_id,
    order_date,
    shipped_date,
    DATEDIFF('day', order_date, shipped_date) AS days_diff
FROM {{ ref('fct_orders') }}
WHERE shipped_date IS NOT NULL
  AND shipped_date < order_date
