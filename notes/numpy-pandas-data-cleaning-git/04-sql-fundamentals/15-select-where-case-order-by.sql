-- Week 5: SELECT, WHERE, CASE, and ORDER BY
-- Commit message: Add Week 5 SQL selection filtering and case notes
--
-- Run exercises/sql/week05-sql-fundamentals.sql first.
-- These examples use SQLite-compatible SQL.

-- 1. Select only the columns needed for a question.
SELECT
    order_id,
    order_date,
    product,
    quantity,
    unit_price
FROM week05_orders
ORDER BY order_id;


-- 2. Expressions create derived values for each source row.
SELECT
    order_id,
    quantity * unit_price AS gross_amount,
    quantity * unit_price * (1 - COALESCE(discount_pct, 0)) AS net_amount
FROM week05_orders
WHERE status = 'paid'
ORDER BY net_amount DESC, order_id;

-- COALESCE is used here to define a missing discount as zero. That is a
-- business assumption; use it only when the data definition supports it.


-- 3. WHERE filters source rows before grouping or projection.
SELECT
    order_id,
    product,
    status,
    unit_price
FROM week05_orders
WHERE status = 'paid'
  AND unit_price >= 50
ORDER BY unit_price DESC, order_id;


-- 4. Parentheses make mixed AND/OR rules explicit.
SELECT
    order_id,
    status,
    region,
    unit_price
FROM week05_orders
WHERE status = 'paid'
  AND (region = 'North' OR region = 'West')
ORDER BY region, unit_price DESC, order_id;


-- 5. Useful filtering operators.
SELECT order_id, product, category
FROM week05_orders
WHERE category IN ('Home', 'Electronics')
  AND order_date BETWEEN '2026-01-01' AND '2026-02-28'
  AND product LIKE 'M%'
ORDER BY order_date, order_id;

-- BETWEEN includes both endpoints. ISO-formatted date strings sort
-- chronologically when their format is consistent.


-- 6. CASE assigns a result based on ordered conditions.
SELECT
    order_id,
    status,
    CASE
        WHEN status = 'paid' THEN 'completed'
        WHEN status IN ('cancelled', 'refunded', 'returned') THEN 'not completed'
        ELSE 'needs follow-up'
    END AS order_group
FROM week05_orders
ORDER BY order_id;

-- CASE stops at the first matching WHEN branch. Place more specific
-- conditions before broader conditions when rules can overlap.


-- 7. CASE can calculate conditional metrics.
SELECT
    order_id,
    CASE
        WHEN status = 'paid' THEN quantity * unit_price
        ELSE 0
    END AS paid_gross_amount
FROM week05_orders
ORDER BY order_id;


-- 8. Stable ordering uses a tie-breaker.
SELECT
    product,
    SUM(quantity * unit_price) AS gross_amount
FROM week05_orders
WHERE status = 'paid'
GROUP BY product
ORDER BY gross_amount DESC, product ASC
LIMIT 3;


-- Important reminders
-- - SELECT * is useful for exploration, but explicit columns are safer in
--   reusable analysis and production queries.
-- - WHERE conditions operate on individual input rows.
-- - AND binds more tightly than OR; use parentheses to show intent.
-- - ORDER BY is not guaranteed unless it is explicitly written.
-- - Add a deterministic tie-breaker before LIMIT when rankings matter.
-- - Do not assume aliases can be referenced in WHERE; dialect behavior varies.
