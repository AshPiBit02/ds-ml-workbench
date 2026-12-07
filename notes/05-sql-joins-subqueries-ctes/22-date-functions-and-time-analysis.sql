-- Week 6: Date functions and time-based analysis
-- Commit message: Add Week 6 SQL date functions and time analysis notes
--
-- Run exercises/sql/week06-joins-subqueries-ctes.sql first.
-- These expressions use SQLite date/time functions. Other databases use
-- different functions and interval syntax.

-- Store dates in a consistent, sortable representation such as YYYY-MM-DD.
-- For timestamps, include a consistent time zone policy.

-- 1. Inspect, extract, and format date parts.
SELECT
    order_id,
    order_date,
    date(order_date) AS normalized_date,
    strftime('%Y', order_date) AS order_year,
    strftime('%m', order_date) AS order_month_number,
    strftime('%Y-%m', order_date) AS order_month
FROM orders
ORDER BY order_date, order_id;

-- Invalid or missing date strings can produce NULL from date functions.
-- SQLite does not provide strict column-level DATE validation by default.


-- 2. Filter a complete calendar month using a half-open interval.
SELECT order_id, order_date, status
FROM orders
WHERE order_date >= '2026-02-01'
  AND order_date < '2026-03-01'
ORDER BY order_date, order_id;

-- Half-open ranges include the start and exclude the next period's start.
-- This pattern is safer for timestamps than ending at '23:59:59'.


-- 3. Group orders by month and status.
SELECT
    strftime('%Y-%m', order_date) AS order_month,
    status,
    COUNT(*) AS order_count
FROM orders
WHERE order_date IS NOT NULL
GROUP BY strftime('%Y-%m', order_date), status
ORDER BY order_month, status;


-- 4. Report rows whose date cannot be used for time grouping.
SELECT order_id, order_date, status
FROM orders
WHERE order_date IS NULL
   OR date(order_date) IS NULL
ORDER BY order_id;


-- 5. Calculate elapsed whole days between two dates.
SELECT
    customer_id,
    customer_name,
    signup_date,
    CAST(julianday('2026-03-31') - julianday(signup_date) AS INTEGER)
        AS days_since_signup_at_reference_date
FROM customers
ORDER BY customer_id;

-- The reference date is fixed intentionally for reproducible analysis.
-- CURRENT_DATE is convenient operationally but changes as time passes.


-- 6. Find the first paid order date for each known customer.
SELECT
    customer_id,
    MIN(order_date) AS first_paid_order_date,
    COUNT(*) AS paid_order_count
FROM orders
WHERE status = 'paid'
  AND customer_id IS NOT NULL
  AND order_date IS NOT NULL
GROUP BY customer_id
ORDER BY customer_id;

-- MIN(date) identifies the first observed date, not necessarily the actual
-- first purchase if the source history is incomplete.


-- 7. Build a date-aware customer follow-up cohort.
WITH dated_paid_orders AS (
    SELECT customer_id, order_id, order_date
    FROM orders
    WHERE status = 'paid'
      AND customer_id IS NOT NULL
      AND order_date IS NOT NULL
),
customer_first_order AS (
    SELECT
        customer_id,
        MIN(order_date) AS first_order_date
    FROM dated_paid_orders
    GROUP BY customer_id
)
SELECT
    c.customer_id,
    c.customer_name,
    c.signup_date,
    f.first_order_date,
    CAST(julianday(f.first_order_date) - julianday(c.signup_date) AS INTEGER)
        AS days_to_first_paid_order
FROM customers AS c
LEFT JOIN customer_first_order AS f
    ON c.customer_id = f.customer_id
ORDER BY c.customer_id;


-- 8. Date boundaries and time zones
-- For timestamp columns, define whether stored values are UTC or local time.
-- Convert consistently before grouping by local business day or month.
-- Avoid mixing date-only values, local timestamps, and UTC timestamps in one
-- column without an explicit normalization rule.


-- Important reminders
-- - Check for NULL and invalid date values before date calculations.
-- - Use half-open ranges: start <= timestamp < next_period_start.
-- - Grouping by month should include year, not month number alone.
-- - Fix the reference date in reproducible exercises.
-- - Confirm the timezone and timestamp format before interpreting boundaries.
