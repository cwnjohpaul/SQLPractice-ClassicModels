-- Scenario 3.4: Find all employees who have no direct reports (nobody
-- lists them as reportsTo).
--
-- Same pattern as 2.3 ("products never ordered"), applied to a self-join:
-- self-join employees to itself with the direction REVERSED from 3.1/3.2
-- (there, b.employeeNumber = a.reportsTo found "my manager"; here,
-- b.reportsTo = a.employeeNumber finds "someone who reports to me"), then
-- LEFT JOIN ... WHERE ... IS NULL to find rows with no match.
--
-- Correct on first attempt. Verified: 17 employees with no direct reports,
-- cross-checked exactly against a NOT EXISTS version. Filtering on
-- b.reportsto IS NULL is safe here because a genuine match always carries
-- a non-null value (it equals a.employeeNumber, the primary key, which can
-- never be null) -- so NULL unambiguously means "no report found," not a
-- false positive from some other NULL case.
--
-- Cosmetic note: the output column showing a direct report's name (or
-- NULL) was originally aliased `reportsto`, which reads backwards -- it's
-- not showing who this person reports to, it's showing one of their
-- reports (or nothing). Renamed to `has_report` for clarity below.

SELECT
    a.employeenumber,
    (a.firstname || ' ' || a.lastname) AS Employee_name,
    (b.firstname || ' ' || b.lastname) AS has_report
FROM employees a
LEFT JOIN employees b
    ON b.reportsto = a.employeeNumber
WHERE b.reportsto IS NULL
ORDER BY a.employeenumber;
