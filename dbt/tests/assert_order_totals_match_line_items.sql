-- # ---------------------------------------------------------------- #              
--  Test: Order total must equal sum of line totals          
--  A non-empty result = test failure                                 
-- # ---------------------------------------------------------------- #

WITH order_totals_from_header AS (
    SELECT
        order_id,
        order_total
    FROM {{ ref('fct_orders') }}
),

order_totals_from_lines AS (
    SELECT
        order_id,
        SUM(line_total) AS sum_of_lines
    FROM {{ ref('fct_order_items') }}
    GROUP BY 1
),

mismatches AS (
    SELECT
        h.order_id,
        h.order_total AS header_total,
        l.sum_of_lines AS line_items_total,
        ABS(h.order_total - l.sum_of_lines) AS difference
    FROM order_totals_from_header h
    INNER JOIN order_totals_from_lines l ON h.order_id = l.order_id
    WHERE ABS(h.order_total - l.sum_of_lines) > 0.01  -- Allow 1 cent as rounding tolerance
)

SELECT * FROM mismatches
