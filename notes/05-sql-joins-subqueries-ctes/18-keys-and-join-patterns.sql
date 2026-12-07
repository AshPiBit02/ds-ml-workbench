-- Week 6: Keys, relationships, and join patterns
-- Commit message: Add Week 6 SQL keys and join pattern notes
--
-- Run exercises/sql/week06-joins-subqueries-ctes.sql first.

-- 1. Table grain and keys
-- customers: one row per customer_id
-- orders: one row per order_id
-- order_items: one row per item_id (an order can have many items)
-- payments: one row per payment_id (an order can have many payment events)
--
-- A primary key uniquely identifies a row and must not be NULL.
-- A foreign key references a key in another table. It may be nullable if the
-- relationship is optional; the application must define what NULL means.
--
-- Check uniqueness and completeness before relying on a supposed key:
SELECT
    COUNT(*) AS customer_rows,
    COUNT(DISTINCT customer_id) AS distinct_customer_ids,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS null_customer_ids
FROM customers;


-- 2. INNER JOIN: only matching records survive.
SELECT
    o.order_id,
    o.order_date,
    c.customer_id,
    c.customer_name,
    c.region,
    o.status
FROM orders AS o
INNER JOIN customers AS c
    ON o.customer_id = c.customer_id
ORDER BY o.order_id;

-- Order 1008 is absent because C999 does not exist in customers.
-- A NULL join key also does not equal another NULL join key in ordinary SQL.


-- 3. LEFT JOIN: preserve every left-side order.
SELECT
    o.order_id,
    o.customer_id AS order_customer_id,
    c.customer_name,
    c.region
FROM orders AS o
LEFT JOIN customers AS c
    ON o.customer_id = c.customer_id
ORDER BY o.order_id;

-- Unmatched right-side columns become NULL. The left row remains, unless a
-- later WHERE condition removes it.


-- 4. Find unmatched records with an anti-join pattern.
SELECT
    o.order_id,
    o.customer_id
FROM orders AS o
LEFT JOIN customers AS c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL
ORDER BY o.order_id;


-- 5. LEFT JOIN condition placement matters.
-- Keep every order, but attach customer data only for North-region customers.
SELECT
    o.order_id,
    c.customer_name,
    c.region
FROM orders AS o
LEFT JOIN customers AS c
    ON o.customer_id = c.customer_id
   AND c.region = 'North'
ORDER BY o.order_id;

-- Moving c.region = 'North' into WHERE removes unmatched/non-North rows and
-- changes the practical behavior toward an inner filter.


-- 6. Join order items to products.
SELECT
    oi.order_id,
    oi.item_id,
    p.product_name,
    p.category,
    oi.quantity,
    oi.unit_price,
    oi.quantity * oi.unit_price AS line_amount
FROM order_items AS oi
LEFT JOIN products AS p
    ON oi.product_id = p.product_id
ORDER BY oi.order_id, oi.item_id;

-- A left join keeps the line with unknown product P99, but product attributes
-- are NULL. This is often preferable for data-quality investigations.


-- 7. Use explicit aliases and qualified columns.
SELECT
    o.order_id,
    o.status AS order_status,
    p.payment_status,
    p.amount AS payment_amount
FROM orders AS o
LEFT JOIN payments AS p
    ON o.order_id = p.order_id
ORDER BY o.order_id, p.payment_id;

-- Both tables contain order_id. Qualifying columns prevents ambiguity and
-- makes the query's provenance clear.


-- Important reminders
-- - Pick the join type based on which unmatched rows the question requires.
-- - The ON clause describes matching; WHERE filters the joined result.
-- - NULL join keys do not match through equality.
-- - A left join preserves left rows, not necessarily one output row per left
--   key when the right side contains duplicates.
-- - Inspect the key columns and table grain before joining.
