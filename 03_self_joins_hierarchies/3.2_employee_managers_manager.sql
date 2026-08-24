-- Scenario 3.2: List each employee alongside their manager's manager (two
-- levels up).
--
-- Same self-join pattern as 3.1, extended one hop further -- a third alias
-- (c) joined to b.reportsTo the same way b was joined to a.reportsTo.
-- Correct on first attempt.
--
-- Verified: 23 rows. Chain checks out against 3.1 (e.g. Andy Fixter ->
-- William Patterson -> Mary Patterson). Mary Patterson and Jeff Firrelli
-- (both one level below the President) correctly show NULL for
-- "manager's manager," since Diane Murphy (President) has no manager of
-- her own -- the LEFT JOIN chain propagates NULL forward correctly rather
-- than erroring or dropping those rows.

SELECT
    (a.firstname || ' ' || a.lastname) AS Employee_name,
    (b.firstname || ' ' || b.lastname) AS Manager,
    (c.firstname || ' ' || c.lastname) AS Managers_manager
FROM employees a
LEFT JOIN employees b ON a.reportsto = b.employeeNumber
LEFT JOIN employees c ON b.reportsto = c.employeenumber
ORDER BY Employee_name;
