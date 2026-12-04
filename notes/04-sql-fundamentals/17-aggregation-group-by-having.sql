-- Week 5: Aggregation, GROUP BY, and HAVING
-- Commit message: Add Week 5 SQL aggregation group by and having notes
--
-- Run exercises/sql/week05-sql-fundamentals.sql first.

-- 1. Aggregate all rows into a single summary row.
SELECT
    COUNT(*) AS order_count,
    SUM(quantity) AS units_sold,
    SUM(quantity * unit_price) AS gross_revenue,
    AVG(unit_price) AS average_unit_price
FROM week05_orders;


-- 2. GROUP BY changes the output grain to one row per group.
SELECT
    status,
    COUNT(*) AS order_count,
    SUM(quantity * unit_price) AS gross_revenue
FROM week05_orders
GROUP BY status
ORDER BY order_count DESC, status;

-- State the output grain before writing the query:
-- one row per status in this example.


-- 3. Multiple grouping columns create one row per combination.
SELECT
    category,
    region,
    COUNT(*) AS order_count,
    SUM(quantity) AS units_sold,
    SUM(quantity * unit_price) AS gross_revenue
FROM week05_orders
GROUP BY category, region
ORDER BY category, region;

-- A NULL region forms its own group. It is not automatically discarded.


-- 4. WHERE filters source rows before grouping.
SELECT
    region,
    COUNT(*) AS paid_orders,
    SUM(quantity * unit_price) AS paid_gross_revenue
FROM week05_orders
WHERE status = 'paid'
GROUP BY region
ORDER BY paid_gross_revenue DESC;


-- 5. HAVING filters groups after aggregation.
SELECT
    category,
    COUNT(*) AS order_count,
    SUM(quantity * unit_price) AS gross_revenue
FROM week05_orders
GROUP BY category
HAVING COUNT(*) >= 4
ORDER BY gross_revenue DESC;

-- Use WHERE for row-level conditions and HAVING for group-level conditions.


-- 6. Conditional aggregation calculates several metrics in one scan.
SELECT
    category,
    COUNT(*) AS all_orders,
    SUM(CASE WHEN status = 'paid' THEN 1 ELSE 0 END) AS paid_orders,
    SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) AS pending_orders,
    SUM(CASE
        WHEN status = 'paid' THEN quantity * unit_price
        ELSE 0
    END) AS paid_gross_revenue
FROM week05_orders
GROUP BY category
ORDER BY category;


-- 7. Group by month using the ISO date prefix.
SELECT
    substr(order_date, 1, 7) AS order_month,
    COUNT(*) AS order_count,
    SUM(CASE WHEN status = 'paid' THEN 1 ELSE 0 END) AS paid_order_count,
    SUM(CASE
        WHEN status = 'paid' THEN quantity * unit_price
        ELSE 0
    END) AS paid_gross_revenue
FROM week05_orders
WHERE order_date IS NOT NULL
GROUP BY substr(order_date, 1, 7)
ORDER BY order_month;

-- substr() is SQLite-specific. Other databases offer different date
-- extraction or formatting functions.


-- 8. Compare group-level metrics with a ratio.
SELECT
    status,
    COUNT(*) AS order_count,
    1.0 * SUM(quantity * unit_price) / NULLIF(COUNT(*), 0) AS average_gross_per_order
FROM week05_orders
GROUP BY status
ORDER BY average_gross_per_order DESC;

-- NULLIF protects division by zero. The 1.0 encourages non-integer
-- division in SQLite. Define the denominator carefully for real metrics.


-- 9. Distinct counts and missing keys.
SELECT
    region,
    COUNT(*) AS order_count,
    COUNT(customer_id) AS orders_with_customer,
    COUNT(DISTINCT customer_id) AS known_customers
FROM week05_orders
GROUP BY region
ORDER BY region;


-- Important reminders
-- - GROUP BY determines the result's grain.
-- - In portable SQL, every selected expression must be grouped or aggregated.
-- - WHERE filters input rows before aggregation.
-- - HAVING filters completed groups.
-- - Conditional aggregation expresses multiple business metrics together.
-- - Check grouped totals against independently computed source totals.
