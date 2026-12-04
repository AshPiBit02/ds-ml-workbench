-- Week 5: NULL and three-valued logic
-- Commit message: Add Week 5 SQL NULL and three-valued logic notes
--
-- Run exercises/sql/week05-sql-fundamentals.sql first.
-- NULL means unknown, unavailable, or not applicable; it is not zero or
-- an empty string.

-- 1. Find missing values with IS NULL / IS NOT NULL.
SELECT order_id, order_date, customer_id, region, discount_pct
FROM week05_orders
WHERE order_date IS NULL
   OR customer_id IS NULL
   OR region IS NULL
   OR discount_pct IS NULL
ORDER BY order_id;

-- Do not write `discount_pct = NULL`: comparisons with NULL evaluate to
-- UNKNOWN, not TRUE.


-- 2. SQL uses TRUE, FALSE, and UNKNOWN.
-- In a WHERE clause, only TRUE rows pass; FALSE and UNKNOWN are excluded.
SELECT
    order_id,
    discount_pct,
    discount_pct = 0 AS equals_zero,
    discount_pct <> 0 AS not_zero,
    discount_pct IS NULL AS is_missing
FROM week05_orders
ORDER BY order_id;

-- For a NULL discount:
--   NULL = 0       -> UNKNOWN
--   NULL <> 0      -> UNKNOWN
--   NULL IS NULL   -> TRUE
--
-- Useful logic examples:
--   TRUE AND UNKNOWN  -> UNKNOWN
--   FALSE AND UNKNOWN -> FALSE
--   TRUE OR UNKNOWN   -> TRUE
--   FALSE OR UNKNOWN  -> UNKNOWN
--   NOT UNKNOWN       -> UNKNOWN


-- 3. Count rows, known values, and unique known values separately.
SELECT
    COUNT(*) AS all_orders,
    COUNT(customer_id) AS orders_with_known_customer,
    COUNT(DISTINCT customer_id) AS distinct_known_customers,
    COUNT(discount_pct) AS orders_with_known_discount
FROM week05_orders;

-- COUNT(*) counts rows. COUNT(column) ignores NULL values.
-- COUNT(DISTINCT column) counts distinct non-NULL values.


-- 4. Aggregates often ignore NULL inputs.
SELECT
    AVG(discount_pct) AS average_known_discount,
    SUM(discount_pct) AS sum_of_known_discounts,
    MIN(discount_pct) AS smallest_known_discount,
    MAX(discount_pct) AS largest_known_discount
FROM week05_orders;

-- Averages over known values do not imply that missing values are zero.
-- Decide whether missing means "no discount" before applying a default.


-- 5. COALESCE supplies an explicit fallback.
SELECT
    order_id,
    discount_pct,
    COALESCE(discount_pct, 0) AS assumed_discount_pct
FROM week05_orders
ORDER BY order_id;

-- COALESCE returns the first non-NULL argument. The fallback is a
-- semantic decision, not merely a syntax convenience.


-- 6. NULL can propagate through arithmetic.
SELECT
    order_id,
    quantity * unit_price AS gross_amount,
    quantity * unit_price * (1 - discount_pct) AS amount_using_recorded_discount,
    quantity * unit_price * (1 - COALESCE(discount_pct, 0)) AS amount_assuming_no_missing_discount
FROM week05_orders
ORDER BY order_id;


-- 7. NOT IN can behave unexpectedly if the list contains NULL.
-- This query illustrates the issue; it is not a robust anti-join pattern.
SELECT order_id, customer_id
FROM week05_orders
WHERE customer_id NOT IN ('C001', NULL);

-- For values not equal to C001, comparison with the NULL list member is
-- UNKNOWN. Prefer an explicit IS NOT NULL condition or NOT EXISTS for
-- more complex exclusion checks.


-- 8. NULL is different from an empty string.
SELECT order_id, customer_id
FROM week05_orders
WHERE customer_id = '';

-- The dataset uses NULL for the unknown customer, not an empty string.
-- Real sources may use both representations and need an explicit audit.


-- Important reminders
-- - Use IS NULL and IS NOT NULL to test missing values.
-- - WHERE keeps only TRUE; UNKNOWN does not pass.
-- - COALESCE changes the meaning of a calculation when it replaces NULL.
-- - COUNT(column) and most numeric aggregates ignore NULL inputs.
-- - A query returning no rows is not proof that no values are missing;
--   check the predicate and three-valued logic.
