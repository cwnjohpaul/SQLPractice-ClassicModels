-- Scenario 2.5: Find the single highest-value order for each customer.
--
-- Clarified up front: "an order" is inherently the sum of all its line
-- items (there's no such thing as a "partial order value" in this schema)
-- -- so this requires summing quantityOrdered*priceEach WITHIN each order
-- first, then finding the single highest-summed order PER CUSTOMER. "Single"
-- just means "the one best order," not "skip the summing step."
--
-- Attempt history:
--   v1: Total_value computed per LINE ITEM (no aggregation), then
--       MAX(Total_value) grouped by customer. Bug: grabs a customer's single
--       biggest line item across all their orders, not the total of their
--       biggest full order. E.g. order 10165 has 18 line items, none over
--       ~$7,406 individually, but the order sums to $67,392.85 -- a very
--       different number.
--
--   v2: fixed the per-order sum with SUM() OVER (PARTITION BY orderNumber)
--       + DISTINCT to collapse repeated rows -- correct per-order totals,
--       but still listed EVERY order for EVERY customer sorted globally,
--       not narrowed to one (best) order per customer.
--
--   v3: added a 4-CTE chain -- MAX(sum) OVER (PARTITION BY customernumber)
--       to broadcast each customer's own max, then RANK() OVER
--       (PARTITION BY maxsum ORDER BY sum DESC) filtered to rax=1.
--       This actually produced the correct 98-row result (verified: no two
--       customers in this dataset share an identical max order value, so
--       partitioning by the derived `maxsum` happened to isolate each
--       customer correctly) -- but it's fragile: correctness here depends
--       on dollar-value uniqueness plus RANK()'s tie-handling as an
--       implicit safety net, rather than being obviously correct by
--       construction.
--
--   v4 (final): simplified to 2 CTEs. SUM() with GROUP BY
--       (customernumber, orderNumber) gets real per-order totals directly
--       (no window-function-plus-DISTINCT trick needed), then RANK() OVER
--       (PARTITION BY customernumber ORDER BY maxsum DESC) ranks each
--       customer's own orders against each other -- unambiguous, no
--       reliance on coincidental uniqueness.
--
-- Verified: 98 rows, 98 distinct customers (one per customer who has
-- ordered), values match ground truth exactly (customer 148 -> order
-- 10165 -> $67,392.85, etc).

WITH TOTAL_ORDER AS (
    SELECT
        o.customernumber,
        o.orderNumber,
        SUM((quantityordered * priceeach)) AS maxsum
    FROM Orderdetails od
    JOIN orders o ON o.ordernumber = od.ordernumber
    GROUP BY o.customernumber, o.ordernumber
),
rank_num AS (
    SELECT *,
        RANK() OVER (PARTITION BY customernumber ORDER BY maxsum DESC) AS rax
    FROM Total_order
)
SELECT *
FROM rank_num
WHERE rax = 1
ORDER BY maxsum DESC;
