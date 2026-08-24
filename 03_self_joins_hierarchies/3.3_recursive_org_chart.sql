-- Scenario 3.3: Recursive CTE printing the full org chart with a `level`
-- column showing depth from the top.
--
-- New mechanic vs. 3.1/3.2's chained self-joins: those only worked because
-- the depth (3 levels) was already known. A recursive CTE handles arbitrary
-- depth without knowing it in advance.
--
-- Attempt history (this concept was new -- background covered first):
--   v1: SELECT reportsto as org_chart FROM employees UNION ALL
--       SELECT org_chart + 1 FROM CTE
--       Bug (conceptual, twice): tried to reach "the next level" by
--       incrementing a VALUE (reportsTo, an employee ID number) instead of
--       JOINING employees back to find whoever's reportsTo points at the
--       previous step's people. Also: anchor selected ALL employees
--       instead of just the root (reportsTo IS NULL); anchor/recursive
--       column counts didn't match (required to be identical, in the same
--       order, every branch of a recursive CTE).
--
--   v2: fixed the anchor to WHERE reportsTo IS NULL, but recursive member
--       still had no JOIN back to employees at all.
--
--   v3 (final): anchor = employees with reportsTo IS NULL (level 0).
--       Recursive member joins employees e to the CTE's own previous
--       output, matching e.reportsTo = oc.employeeNumber, incrementing
--       level by 1 each pass. Terminates automatically once a pass finds
--       nobody reporting to the last batch.
--
-- Verified: all 23 employees present, 4 levels deep (0-3) -- matches the
-- depth already confirmed manually via 3.1/3.2's chained joins.

WITH RECURSIVE org_chart AS (
    -- anchor: the President, level 0
    SELECT employeeNumber, firstname, lastname, 0 AS level
    FROM employees
    WHERE reportsTo IS NULL

    UNION ALL

    -- recursive: join employees back to the people found in the previous step
    SELECT e.employeeNumber, e.firstname, e.lastname, oc.level + 1
    FROM employees e
    JOIN org_chart oc ON e.reportsto = oc.employeenumber
)
SELECT level, (firstname || ' ' || lastname) AS name, employeeNumber
FROM org_chart
ORDER BY level, name;
