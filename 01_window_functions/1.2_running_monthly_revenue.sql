-- Scenario 1.2: Compute a running monthly total of order revenue over time.
--
-- Attempt history:
--   v1 (final on first try): correct structure -- CTE aggregates revenue per
--   month, outer query applies SUM() OVER (ORDER BY date) for a running total.
--
-- Note (precision, not a bug): rounding quantityOrdered * priceEach PER LINE
-- ITEM before summing accumulates rounding error across 2,996 line items
-- (~$60 drift on a ~$9.6M total here). Round only at final display time when
-- precision matters -- left as-is below to match the originally verified
-- version, but worth remembering for future queries.

WITH Total_monthly_rev AS (
    SELECT
        substring(x.orderdate, 1, 7) AS date,
        SUM(ROUND(o.quantityordered * o.priceeach)) AS order_revenue
    FROM orderdetails o
    JOIN orders x ON o.orderNumber = x.orderNumber
    GROUP BY date
)
SELECT
    date,
    order_revenue,
    SUM(order_revenue) OVER (ORDER BY date) AS RollingSum_total_orders
FROM Total_monthly_rev;
