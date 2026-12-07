# SQL Week 6 Notes

## Purpose

This folder covers relational analysis across tables: keys and relationships,
inner and outer joins, join cardinality, subqueries, `EXISTS`, common table
expressions (CTEs), and date-based analysis.

Examples use SQLite-compatible SQL and the small, intentionally imperfect
dataset in `exercises/sql/week06-joins-subqueries-ctes.sql`. The dataset
contains unmatched keys, customers without orders, orders with multiple line
items, and orders with multiple payments so that join behavior can be
investigated rather than assumed.

## Learning goals

- Identify table grain, primary keys, foreign keys, and nullable relationships.
- Choose an inner, left, or anti-join pattern based on which records must remain.
- Predict join cardinality and detect row multiplication before trusting totals.
- Use `EXISTS` and `NOT EXISTS` for membership and unmatched-record questions.
- Use scalar, multi-row, and correlated subqueries appropriately.
- Break multi-step analyses into readable, testable CTEs.
- Filter and summarize dates while accounting for missing or malformed values.
- Reconcile row counts, distinct keys, and business totals after joins.

## Recommended order

1. `18-keys-and-join-patterns.sql`
2. `19-join-cardinality-and-reconciliation.sql`
3. `20-subqueries-and-exists.sql`
4. `21-ctes-and-analytical-pipelines.sql`
5. `22-date-functions-and-time-analysis.sql`
6. Load and explore `exercises/sql/week06-joins-subqueries-ctes.sql`.

## Join reasoning checklist

Before joining tables:

1. State the grain of each table, such as one row per order or one row per
   order line.
2. Identify the join key and test whether it is unique on either side.
3. Predict whether the relationship is one-to-one, one-to-many, or
   many-to-many.
4. Decide whether unmatched left or right records should be retained.
5. Compare row counts, distinct keys, and relevant totals before and after.

## Core distinctions

- An inner join returns matching rows only.
- A left join keeps every left-side row, but right-side duplicate keys can
  still multiply those rows.
- `COUNT(*)` after a join counts joined rows, not necessarily distinct entities.
- `EXISTS` tests whether a match exists without producing one result per match.
- A CTE names an intermediate result; it does not automatically materialize it.
- Date functions and date storage conventions vary between SQL dialects.

## Commit message

Add Week 6 SQL joins subqueries and CTEs overview
