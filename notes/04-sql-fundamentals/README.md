# SQL Week 5 Notes

## Purpose

This folder covers SQL fundamentals for answering analytical questions:
filtering and ordering records, conditional logic, handling `NULL`, and
grouping data to calculate useful metrics.

The examples use SQLite-compatible SQL and the practice table in
`exercises/sql/week05-sql-fundamentals.sql`. The dataset is intentionally
small enough to check by hand and includes multiple months, categories,
statuses, and missing values.

## Learning goals

- Read selected columns from a table with `SELECT`.
- Filter records using `WHERE` and reason about condition precedence.
- Build business categories and conditional metrics with `CASE`.
- Sort and limit results deliberately.
- Interpret `NULL` using SQL's three-valued logic.
- Choose correctly between `COUNT(*)`, `COUNT(column)`, and
  `COUNT(DISTINCT column)`.
- Aggregate with `GROUP BY`, filter groups with `HAVING`, and distinguish
  row-level from group-level conditions.
- Check results with small hand calculations and explicit row counts.

## Recommended order

1. Run `exercises/sql/week05-sql-fundamentals.sql` in a SQLite database.
2. `15-select-where-case-order-by.sql`
3. `16-null-and-three-valued-logic.sql`
4. `17-aggregation-group-by-having.sql`
5. Complete the practice questions in the dataset script without copying
   example answers.

## Query reasoning workflow

Before writing a query, identify:

1. The output grain: one row per order, month, category, or another entity.
2. Which rows qualify before aggregation.
3. Which values are missing and how missingness affects the metric.
4. Which groups should be retained after aggregation.
5. How the result can be checked independently.

## Logical query processing

A useful conceptual order is:

```text
FROM
WHERE
GROUP BY
HAVING
SELECT
ORDER BY
LIMIT
```

This helps explain why `WHERE` filters input rows before grouping, while
`HAVING` filters completed groups.

## Dialect note

The examples are written for SQLite, which is convenient for local practice.
Core `SELECT`, filtering, `CASE`, grouping, and `NULL` concepts transfer to
other relational databases, but date functions, quoting, limits, and some type
behaviors vary by SQL dialect.

## Commit message

Add Week 5 SQL fundamentals overview and roadmap notes
