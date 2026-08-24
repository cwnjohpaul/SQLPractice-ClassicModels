-- Scenario 2.2: Use a CTE to compute each employee's total sales, then rank
-- employees within their office.
--
-- Attempt history:
--   v1: RANK() OVER (ORDER BY Total_sales DESC) -- no PARTITION BY at all,
--       and no join to officeCode anywhere in the query. Produced one
--       single global ranking across the whole company instead of a
--       separate ranking per office.
--       Also used INNER JOINs, which silently dropped the 8 employees who
--       aren't sales reps (execs/managers with no assigned customers) --
--       arguably the right end result, but happening implicitly rather
--       than as a deliberate choice.
--       Also used concat() -- MySQL/Postgres syntax, not available in
--       SQLite (which uses ||). Not a bug for the MySQL-oriented dataset
--       this is built for, just a sandbox compatibility note.
--
--   v2 (final): switched to LEFT JOINs so every employee is retained
--       through the aggregation (non-reps end up with a NULL total), added
--       PARTITION BY officecode to the RANK(), and explicitly filtered out
--       non-selling employees with WHERE Total_Sales IS NOT NULL at the end
--       -- same practical result as v1's inner joins, but explicit rather
--       than incidental.
--
-- Verified: 15 sales reps across 7 offices, each office independently
-- re-starts its ranking at 1 (e.g. Leslie Jennings #1 at office 1, Gerard
-- Hernandez #1 at office 4).
--
-- Note: "sales" here is measured via payments received from a rep's
-- assigned customers (no direct sales/commission table exists in this
-- schema). An equally defensible alternative would be order value from
-- orders/orderdetails -- payments reflect cash actually collected, order
-- value reflects bookings, and the two can differ if orders are unpaid or
-- pending. Worth being aware this is a modeling choice, not the only answer.

WITH Total_Sales_CTE AS (
    SELECT
        OFI.officecode,
        E.employeeNumber,
        (firstname || ' ' || lastname) AS `full name`,
        SUM(P.amount) AS Total_Sales
    FROM employees E
    LEFT JOIN customers C ON employeeNumber = salesRepEmployeeNumber
    LEFT JOIN payments P ON C.customerNumber = P.customerNumber
    LEFT JOIN offices OFI ON E.officecode = OFI.officecode
    GROUP BY employeenumber
)
SELECT
    officecode,
    employeenumber,
    `full name`,
    Total_Sales,
    RANK() OVER (PARTITION BY officecode ORDER BY Total_Sales DESC) AS `Rank`
FROM Total_Sales_CTE
WHERE Total_Sales IS NOT NULL;
