# SQL Practice — classicmodels dataset

Advanced SQL practice project built on the classic "classicmodels" sample database
(offices → employees → customers → orders → orderdetails → products → productlines,
plus payments). Working database: `data/classicmodels_clean.db` (SQLite).

## Structure

Each scenario lives in its own `.sql` file, organized by topic folder. Every file
follows the same format:

- **Scenario** — the practice prompt
- **Attempt history** — bugs hit along the way and why they were wrong
- **Final query** — the corrected, verified solution

## Progress

- [x] 01 — Window functions (all done: 1.1-1.5)
- [x] 02 — Subqueries & CTEs (all done: 2.1-2.5)
- [x] 03 — Self-joins & hierarchies (all done: 3.1-3.4)
- [ ] 04 — Multi-table joins with aggregation
- [ ] 05 — Date/time analysis
- [ ] 06 — CASE statements / pivoting
- [ ] 07 — Data quality / integrity checks
- [ ] 08 — Query optimization

See `data/DATA_CLEANING.md` for the cleaning pass done on the raw dataset before
practice started.

## Running a query

```bash
sqlite3 data/classicmodels_clean.db < 01_window_functions/1.1_rank_customers_by_country.sql
```
