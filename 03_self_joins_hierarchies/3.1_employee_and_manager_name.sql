-- Scenario 3.1: List each employee alongside their manager's name.
--
-- Attempt history:
--   v1: JOIN employees b ON b.employeeNumber = a.employeeNumber
--       Bug: this matches each employee to ITSELF -- b ends up being the
--       exact same row as a, so the join accomplishes nothing.
--
--   v2 (final): ON a.reportsTo = b.employeeNumber
--       Correct self-join key -- a is "the employee," b is "whoever that
--       employee's reportsTo value points to" (their manager). Same table,
--       two different roles in one query.
--       Used LEFT JOIN (not INNER JOIN) so the President (reportsTo IS
--       NULL, top of the org chart) is retained with a NULL manager column
--       instead of being silently dropped.
--
-- Verified: all 23 employees present, including Diane Murphy (President,
-- NULL manager) at the top; spot-checked the reporting chain (e.g. Anthony
-- Bow's 6 direct reports all correctly show him as manager).

SELECT
    a.employeenumber,
    a.reportsto,
    (a.firstname || ' ' || a.lastname) AS Employee_name,
    (b.firstname || ' ' || b.lastname) AS Manager
FROM employees a
LEFT JOIN employees b
    ON a.reportsto = b.employeeNumber
ORDER BY a.employeenumber;
