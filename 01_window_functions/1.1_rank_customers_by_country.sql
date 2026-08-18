-- Scenario 1.1: Rank customers within each country by total payments received.
--
-- Attempt history:
--   v1: SELECT ... payments.amount ... JOIN ... ORDER BY amount DESC
--       Bug: no aggregation at all -- one row per PAYMENT, not per customer.
--       A customer with 4 payments showed up as 4 separate rows.
--
--   v2: SELECT country, SUM(amount) ... GROUP BY country
--       Bug: grouped at the COUNTRY level, losing the customer entirely.
--       Nothing left to rank.
--
--   v3: SUM(amount) OVER (PARTITION BY country ORDER BY amount) AS Total
--       Bug: this is a running/cumulative sum ordered by individual payment
--       amount, not a per-customer total. Still payment-level grain, and no
--       RANK()/DENSE_RANK() was used at all.
--
--   v4 (final): aggregate to customer-level first (GROUP BY customer,
--       wrapping amount in SUM()), THEN rank the aggregated result with
--       RANK() OVER (PARTITION BY country ORDER BY total DESC).
--
-- Lesson: GROUP BY collapses rows; PARTITION BY does not. Aggregate first,
-- then window-rank the aggregated result.

WITH Total_payment AS (
    SELECT
        C.customernumber customer_number,
        C.customername name,
        C.country country,
        SUM(P.amount) amount
    FROM customers C
    JOIN payments P ON C.customerNumber = P.customerNumber
    GROUP BY name, customer_number
)
SELECT
    name,
    country,
    amount,
    RANK() OVER (PARTITION BY country ORDER BY amount DESC) AS Total
FROM Total_payment;
