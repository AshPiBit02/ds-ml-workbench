-- Week 6: Subqueries, correlated queries, EXISTS, and anti-joins
-- Commit message: Add Week 6 SQL subqueries and exists notes
--
-- Run exercises/sql/week06-joins-subqueries-ctes.sql first.

-- A subquery is a query nested inside another query. Choose its form based on
-- the relationship between the inner result and the outer rows.

-- 1. Scalar subquery: one value, such as a global average.
SELECT
    order_id,
    customer_id,
    status
FROM orders
WHERE order_id > (
    SELECT AVG(order_id)
    FROM orders
)
ORDER BY order_id;

-- A scalar subquery should return one value. If it returns multiple rows,
-- behavior varies by database and can indicate a logic error.


-- 2. IN subquery: membership in a set.
SELECT
    c.customer_id,
    c.customer_name
FROM customers AS c
WHERE c.customer_id IN (
    SELECT o.customer_id
    FROM orders AS o
    WHERE o.status = 'paid'
      AND o.customer_id IS NOT NULL
)
ORDER BY c.customer_id;


-- 3. EXISTS: test whether at least one matching row exists.
SELECT
    c.customer_id,
    c.customer_name
FROM customers AS c
WHERE EXISTS (
    SELECT 1
    FROM orders AS o
    WHERE o.customer_id = c.customer_id
      AND o.status = 'paid'
)
ORDER BY c.customer_id;

-- EXISTS expresses a semi-join: it keeps a customer once regardless of how
-- many paid orders match.


-- 4. NOT EXISTS: find customers without paid orders.
SELECT
    c.customer_id,
    c.customer_name
FROM customers AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders AS o
    WHERE o.customer_id = c.customer_id
      AND o.status = 'paid'
)
ORDER BY c.customer_id;

-- This includes customers with no orders and customers with only non-paid
-- orders. State which interpretation the analysis needs.


-- 5. Correlated subquery: compare each order with its own customer's average.
SELECT
    o.order_id,
    o.customer_id,
    o.order_date,
    o.status
FROM orders AS o
WHERE o.order_id > (
    SELECT AVG(o2.order_id)
    FROM orders AS o2
    WHERE o2.customer_id = o.customer_id
)
ORDER BY o.customer_id, o.order_id;

-- The inner query refers to o.customer_id from the outer query. Conceptually,
-- the condition is evaluated for each outer customer row.


-- 6. Correlated EXISTS for high-value orders.
SELECT
    o.order_id,
    o.customer_id,
    o.status
FROM orders AS o
WHERE EXISTS (
    SELECT 1
    FROM order_items AS oi
    WHERE oi.order_id = o.order_id
      AND oi.quantity * oi.unit_price >= 100
)
ORDER BY o.order_id;


-- 7. Anti-join using NOT EXISTS: find orders with no payment row.
SELECT
    o.order_id,
    o.status
FROM orders AS o
WHERE NOT EXISTS (
    SELECT 1
    FROM payments AS p
    WHERE p.order_id = o.order_id
)
ORDER BY o.order_id;


-- 8. Why NOT IN can be unsafe when the subquery contains NULL.
-- This query is included as a cautionary example.
SELECT c.customer_id
FROM customers AS c
WHERE c.customer_id NOT IN (
    SELECT o.customer_id
    FROM orders AS o
);

-- The subquery contains a NULL customer_id. A NOT IN comparison may evaluate
-- to UNKNOWN for every candidate, returning no customers. Prefer NOT EXISTS
-- for robust anti-joins, or explicitly exclude NULL from the subquery.


-- 9. Derived table: aggregate, then filter the result.
SELECT
    customer_id,
    paid_orders,
    paid_order_id_average
FROM (
    SELECT
        customer_id,
        COUNT(*) AS paid_orders,
        AVG(order_id) AS paid_order_id_average
    FROM orders
    WHERE status = 'paid'
      AND customer_id IS NOT NULL
    GROUP BY customer_id
) AS customer_summary
WHERE paid_orders >= 2
ORDER BY customer_id;


-- Important reminders
-- - Scalar subqueries should return one value.
-- - IN is suitable for set membership, but NULLs require care with NOT IN.
-- - EXISTS / NOT EXISTS express existence without multiplying outer rows.
-- - Correlated subqueries depend on the current outer row.
-- - For complex queries, compare a subquery with a join or CTE for clarity.
