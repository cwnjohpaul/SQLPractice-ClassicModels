-- Scenario 1.3: Month-over-month % change in total sales, using LAG().
--
-- Attempt history:
--   v1: LAG(order_revenue, 1, 0) OVER (ORDER BY order_revenue)
--       Bug: ordered the window by REVENUE VALUE instead of by DATE. LAG()
--       fetches whatever row comes before in the ORDER BY sequence -- since
--       the sequence was revenue instead of time, "previous" ended up being
--       an unrelated month that happened to have a similar revenue value
--       (e.g. March's "prior" was June's revenue, not February's).
--       Also: default value of 0 for the missing first row risks a
--       division-by-zero on row 1.
--
--   v2 (final): LAG(order_revenue, 1) OVER (ORDER BY date)
--       Correct -- walks chronologically, first row naturally returns NULL
--       instead of a fragile 0 default.
--
-- Lesson: ORDER BY inside OVER() should reflect the dimension you're
-- actually walking along (time, here) -- not the value being compared.

WITH Total_monthly_rev AS (
    SELECT
        substring(x.orderdate, 1, 7) AS date,
        SUM(ROUND(o.quantityordered * o.priceeach)) AS order_revenue
    FROM orderdetails o
    JOIN orders x ON o.orderNumber = x.orderNumber
    GROUP BY date
),
TOTAL AS (
    SELECT
        date,
        order_revenue,
        LAG(order_revenue, 1) OVER (ORDER BY date) AS Lag_return
    FROM Total_monthly_rev
)
SELECT
    date,
    order_revenue,
    ((order_revenue - Lag_return) / Lag_return) * 100 AS `%Month_over_month`
FROM TOTAL;
