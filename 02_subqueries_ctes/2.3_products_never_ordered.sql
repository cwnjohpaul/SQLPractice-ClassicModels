-- Scenario 2.3: Find products that have never appeared in an order.
--
-- Attempt history:
--   v1: RIGHT JOIN products onto the orders/orderdetails combo, filtered to
--       rows where the orderdetails side came back NULL. Correct logic, but
--       failed in this sandbox's SQLite 3.37.2 (RIGHT JOIN wasn't added
--       until SQLite 3.39, mid-2022) -- would run fine on MySQL, this
--       dataset's actual target platform.
--
--   v2 (final): rewritten as LEFT JOIN, which is the more conventional
--       choice anyway -- RIGHT JOIN is logically just LEFT JOIN with the
--       table order flipped, so most codebases standardize on always
--       writing LEFT JOIN (start from the table you care about, keep
--       everything from there) rather than switching keywords by direction.
--       Also dropped the join to `orders` entirely -- it wasn't needed;
--       orderdetails.productCode alone is enough to check whether a product
--       has ever appeared on an order line.
--
-- Verified: exactly 1 of 110 products ('1985 Toyota Supra') has never been
-- ordered. Cross-checked against a NOT EXISTS version -- both agree.

SELECT P.productName
FROM Products P
LEFT JOIN orderdetails OD ON OD.productCode = P.productCode
WHERE OD.productCode IS NULL;
