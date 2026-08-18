# Data cleaning notes

Source: `mysqlsampledatabase.sql` (MySQL dump), converted and loaded into SQLite as
`classicmodels_clean.db`. Row counts unchanged from the original dump — no records
were dropped, only whitespace was normalized.

## Checked, found clean (no action needed)
- Referential integrity across all 8 tables (no orphaned foreign keys)
- Duplicate rows (customers, employees, products)
- Negative/zero quantities, prices, or payment amounts
- Date logic (`shippedDate` before `orderDate`, `requiredDate` before `orderDate`)
- `buyPrice` > `MSRP` (selling at a loss)

## Fixed
Trailing/leading whitespace, found via `col != TRIM(col)` sweep across all text
columns in `customers`, `products`, `employees`, `offices`:

| Column | Rows fixed | Example |
|---|---|---|
| `customers.contactFirstName` | 44 | `"Carine "` → `"Carine"` |
| `customers.country` | 2 | `"Norway  "` → `"Norway"` (was splitting country groupings) |
| `customers.city` | 2 | `"Auckland  "` → `"Auckland"` (same grouping issue) |
| `customers.phone` | 1 | leading space |
| `customers.addressLine1` | 1 | trailing space |
| `customers.postalCode` | 1 | leading space |

## Known data characteristics (not errors — left as-is)
- 22 customers have `salesRepEmployeeNumber IS NULL` (no assigned rep) — use
  `LEFT JOIN`, not `INNER JOIN`, when a query should include all customers.
- Some `Cancelled` / `Disputed` / `Resolved` orders still carry a non-null
  `shippedDate` — this reflects real order lifecycle (shipped, then disputed/
  cancelled after the fact), not a data error.
