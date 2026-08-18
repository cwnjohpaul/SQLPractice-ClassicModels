-- Scenario 1.4: Top 3 best-selling products (by quantity) within each
-- product line.
--
-- Attempt history:
--   v1: GROUP BY productCode (unqualified)
--       Bug: ambiguous once products and orderdetails are joined -- both
--       tables have a productCode column. SQLite refuses outright
--       ("ambiguous column name"); MySQL is more permissive and may
--       silently guess, which is worse. Always qualify (P.productCode).
--
--       Also: RANK() OVER (PARTITION BY productline ORDER BY Total_sales)
--       with no DESC defaults to ascending, so "Rank <= 3" returned the
--       three WORST sellers per line, not the best.
--
--   v2 (final): qualified GROUP BY P.productCode, added ORDER BY
--       Total_sales DESC.
--
-- Lesson: window functions can't be filtered directly in WHERE -- rank in
-- one CTE/subquery, filter in the outer query. And double-check ASC vs DESC
-- against what "top" actually means for the metric in question.

WITH First_CTE AS (
    SELECT
        P.ProductCode,
        P.ProductLine,
        SUM(O.quantityordered) AS Total_sales
    FROM products P
    JOIN orderdetails O ON P.productCode = O.ProductCode
    GROUP BY P.productCode
),
Second_CTE AS (
    SELECT
        ProductCode,
        ProductLine,
        Total_sales,
        RANK() OVER (PARTITION BY productline ORDER BY Total_sales DESC) AS `Rank`
    FROM First_CTE
)
SELECT *
FROM Second_CTE
WHERE `Rank` <= 3;
