-- Week 6: Join cardinality, fanout, and reconciliation
-- Commit message: Add Week 6 SQL join cardinality and reconciliation notes
--
-- Run exercises/sql/week06-joins-subqueries-ctes.sql first.

-- 1. Count child rows per parent to understand relationships.
SELECT
    order_id,
    COUNT(*) AS item_rows
FROM order_items
GROUP BY order_id
ORDER BY order_id;

SELECT
    order_id,
    COUNT(*) AS payment_rows
FROM payments
GROUP BY order_id
ORDER BY order_id;


-- 2. Compare table sizes and key counts before joining.
SELECT
    (SELECT COUNT(*) FROM orders) AS order_rows,
    (SELECT COUNT(DISTINCT order_id) FROM orders) AS distinct_orders,
    (SELECT COUNT(*) FROM order_items) AS item_rows,
    (SELECT COUNT(DISTINCT order_id) FROM order_items) AS orders_with_items,
    (SELECT COUNT(*) FROM payments) AS payment_rows,
    (SELECT COUNT(DISTINCT order_id) FROM payments) AS orders_with_payments;


-- 3. One-to-many join: order totals become repeated on each item row.
SELECT
    o.order_id,
    o.status,
    oi.item_id,
    oi.quantity * oi.unit_price AS line_amount
FROM orders AS o
LEFT JOIN order_items AS oi
    ON o.order_id = oi.order_id
ORDER BY o.order_id, oi.item_id;

-- COUNT(*) here counts joined rows, not orders. Use COUNT(DISTINCT
-- o.order_id) if the question asks for distinct orders.


-- 4. A fanout trap: joining two one-to-many tables at once.
SELECT
    o.order_id,
    COUNT(oi.item_id) AS item_count_after_join,
    COUNT(p.payment_id) AS payment_count_after_join,
    SUM(oi.quantity * oi.unit_price) AS line_revenue_after_join,
    SUM(p.amount) AS payment_amount_after_join
FROM orders AS o
LEFT JOIN order_items AS oi
    ON o.order_id = oi.order_id
LEFT JOIN payments AS p
    ON o.order_id = p.order_id
GROUP BY o.order_id
ORDER BY o.order_id;

-- Order 1001 has 2 items and 2 payments: the raw join creates 2 x 2 = 4
-- combinations. Both item revenue and payment amounts are repeated.
-- DISTINCT on a sum is not a general repair: equal-valued legitimate rows
-- could be incorrectly collapsed.


-- 5. Aggregate each child table to the order grain before combining.
WITH item_totals AS (
    SELECT
        order_id,
        COUNT(*) AS item_count,
        SUM(quantity * unit_price) AS merchandise_total
    FROM order_items
    GROUP BY order_id
),
payment_totals AS (
    SELECT
        order_id,
        COUNT(*) AS payment_count,
        SUM(CASE WHEN payment_status = 'settled' THEN amount ELSE 0 END)
            AS settled_total
    FROM payments
    GROUP BY order_id
)
SELECT
    o.order_id,
    o.status,
    COALESCE(i.item_count, 0) AS item_count,
    i.merchandise_total,
    COALESCE(p.payment_count, 0) AS payment_count,
    COALESCE(p.settled_total, 0) AS settled_total
FROM orders AS o
LEFT JOIN item_totals AS i
    ON o.order_id = i.order_id
LEFT JOIN payment_totals AS p
    ON o.order_id = p.order_id
ORDER BY o.order_id;

-- Each CTE has at most one row per order_id before the joins. This preserves
-- the order grain and prevents item-payment combinations.


-- 6. Reconcile merchandise totals independently.
SELECT SUM(quantity * unit_price) AS source_item_total
FROM order_items;

SELECT SUM(line_total) AS summed_order_item_total
FROM (
    SELECT
        order_id,
        SUM(quantity * unit_price) AS line_total
    FROM order_items
    GROUP BY order_id
);


-- 7. Detect unmatched child keys.
SELECT oi.order_id, oi.product_id
FROM order_items AS oi
LEFT JOIN products AS p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

SELECT p.payment_id, p.order_id
FROM payments AS p
LEFT JOIN orders AS o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL;


-- Important reminders
-- - A one-to-many join increases rows from the parent grain to the child grain.
-- - Joining two many-side tables directly can multiply each other's measures.
-- - Pre-aggregate each child relation to the intended join grain first.
-- - Compare counts, distinct parent keys, and sums before and after joins.
-- - COALESCE is useful for missing aggregate rows only when zero is the
--   appropriate business meaning.
