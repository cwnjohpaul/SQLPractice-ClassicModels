-- Scenario 2.1: Find customers whose total order value is above the average
-- across all customers.
--
-- Attempt history:
--   v1 (correct on first try): compute each customer's total order value in
--   a CTE, then use AVG(OrderValue) OVER() with NO PARTITION BY in a second
--   CTE to broadcast the global average onto every row, then filter in the
--   outer query.
--
-- Verified: true average across 98 paying customers = 98,001.945 (exact
-- match). 32 of 98 customers land above it -- makes sense for a right-skewed
-- revenue distribution (a handful of big spenders pull the mean above where
-- most customers sit).
--
-- Note: this is technically a "subqueries & CTEs" scenario, but a window
-- function (AVG() OVER() with no PARTITION BY) solves it cleanly without a
-- correlated subquery or self-join -- worth remembering as an alternative
-- pattern any time you need to compare a row against an aggregate of the
-- whole set.
--
-- Portability note: GROUP BY x.customerNumber while selecting C.CustomerName
-- (from a different joined table) works here since customerName is
-- functionally dependent on customerNumber -- but that dependency spans two
-- tables joined on equality, which is a murkier case for strict-mode
-- engines (MySQL's ONLY_FULL_GROUP_BY) to verify than a same-table
-- dependency. Worth double-checking if this pattern ever throws a strict
-- mode error elsewhere.

WITH Total_Order AS (
    SELECT
        C.CustomerName,
        X.customernumber,
        SUM((O.quantityordered * O.priceeach)) AS OrderValue
    FROM Orderdetails O
    JOIN orders X ON O.orderNumber = X.orderNumber
    JOIN Customers C ON C.Customernumber = X.customerNumber
    GROUP BY x.customerNumber
    ORDER BY 2
),
Total_AVG AS (
    SELECT
        Customernumber,
        customername,
        OrderValue,
        AVG(ORDERVALUE) OVER () AS Total_Average
    FROM Total_order
)
SELECT Customernumber, customername
FROM Total_AVG
WHERE ordervalue > Total_Average
ORDER BY 2;
