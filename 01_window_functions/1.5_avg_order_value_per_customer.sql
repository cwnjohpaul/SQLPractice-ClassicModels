-- Scenario 1.5: For each customer, show every order alongside their average
-- order value, using AVG() OVER (PARTITION BY customerNumber).
--
-- Note the shape here differs from 1.1-1.4: no collapsing down to one row
-- per customer -- every order row is preserved, each annotated with that
-- customer's average sitting alongside it.
--
-- Attempt history:
--   v1: AVG(orderValue) OVER (PARTITION BY orderNumber)
--       Bug: the CTE already aggregates to one row per ORDER. Partitioning
--       by orderNumber puts each order alone in its own partition of one
--       row, so the "average" is trivially just that order's own value.
--       Needed to partition by the CUSTOMER instead, so the window spans
--       all of that customer's orders together.
--
--   v2 (final): AVG(orderValue) OVER (PARTITION BY CustomerName)
--       Correct -- verified against "Atelier graphique": avg of their 3
--       orders (14571.44, 6066.78, 1676.14) = 7438.12, matches on all 3 rows.
--       Confirmed no duplicate customer names exist in this dataset, so
--       partitioning by name is safe here -- customerNumber would still be
--       the more defensive choice in general since name collisions are a
--       real risk in most real-world data.
--
-- Lesson: same root cause as 1.4 -- always check what grain the CTE/subquery
-- you're building on top of already sits at before choosing a PARTITION BY
-- column, since window functions don't re-collapse rows the way GROUP BY does.

WITH Order_Value AS (
    SELECT
        C.CustomerName,
        O.orderNumber,
        SUM((O.quantityordered * O.priceeach)) AS OrderValue
    FROM Orderdetails O
    JOIN orders X ON O.orderNumber = X.orderNumber
    JOIN Customers C ON C.Customernumber = X.customerNumber
    GROUP BY O.orderNumber
)
SELECT
    CustomerName,
    ordernumber,
    OrderValue,
    AVG(orderValue) OVER (PARTITION BY customerNAME) AS AVGper_order_customer
FROM Order_Value
ORDER BY 1;
