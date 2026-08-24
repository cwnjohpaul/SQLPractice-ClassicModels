-- Scenario 2.4: Find customers who have ordered every product within a
-- given product line (relational division).
--
-- Attempt: initially got stuck after building the base join (orders ->
-- orderdetails -> products -> productlines) without a clear next step.
-- The unlock was recognizing this as a COUNT COMPARISON:
--   1. distinct products a customer has ordered, per product line
--   2. total distinct products that exist, per product line
--   3. a customer "completed" a line when count (1) == count (2)
--
-- Solved independently on the next attempt after that framing -- two CTEs
-- (per-customer-per-line count, per-line total), joined on productLine,
-- filtered to WHERE total = ordered.
--
-- Verified: 16 matches, clustering in the smaller product lines as a sanity
-- check -- Trains (only 3 products total) has 7 customers who completed it;
-- Vintage Cars (24 products) has exactly 1 (customer 141, the biggest
-- spender from section 1); zero matches in Classic Cars (38 products) or
-- Motorcycles (13) -- nobody bought through either full catalog.
--
-- Style note: GROUP BY 1,2 (positional) works but is fragile -- it silently
-- breaks if the SELECT list ever gets reordered. Naming columns explicitly
-- is the safer habit for anything beyond a one-off query.

WITH FIRST_CTE AS (
    SELECT O.customerNumber, P.productline, COUNT(DISTINCT P.PRODUCTCODE) AS P_CODE
    FROM orders o
    JOIN Orderdetails OD ON O.ordernumber = OD.ordernumber
    JOIN products P ON OD.productcode = P.productcode
    GROUP BY 1, 2
),
SECOND_CTE AS (
    SELECT Productline, COUNT(*) AS TOTAL
    FROM products
    GROUP BY 1
)
SELECT F.customernumber, F.productline, F.P_CODE, S.TOTAL
FROM First_CTE F
JOIN Second_CTE S ON S.PRODUCTLINE = F.PRODUCTLINE
WHERE TOTAL = P_CODE;
