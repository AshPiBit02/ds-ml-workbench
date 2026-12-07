-- Week 6: Common table expressions and analytical query pipelines
-- Commit message: Add Week 6 SQL CTE and analytical pipeline notes
--
-- Run exercises/sql/week06-joins-subqueries-ctes.sql first.

-- A CTE names a query result for use by the statement that follows.
-- It improves structure; it does not guarantee storage or materialization.

-- 1. Separate filtering, aggregation, and final selection into named steps.
WITH paid_orders AS (
    SELECT order_id, customer_id, order_date
    FROM orders
    WHERE status = 'paid'
),
customer_order_counts AS (
    SELECT
        customer_id,
        COUNT(*) AS paid_order_count
    FROM paid_orders
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
)
SELECT customer_id, paid_order_count
FROM customer_order_counts
WHERE paid_order_count >= 2
ORDER BY paid_order_count DESC, customer_id;


-- 2. Aggregate child tables to a shared grain before joining.
WITH item_totals AS (
    SELECT
        order_id,
        SUM(quantity * unit_price) AS merchandise_total,
        COUNT(*) AS line_count
    FROM order_items
    GROUP BY order_id
),
settled_payment_totals AS (
    SELECT
        order_id,
        SUM(amount) AS settled_total,
        COUNT(*) AS settled_payment_count
    FROM payments
    WHERE payment_status = 'settled'
    GROUP BY order_id
)
SELECT
    o.order_id,
    o.customer_id,
    i.merchandise_total,
    COALESCE(i.line_count, 0) AS line_count,
    COALESCE(p.settled_total, 0) AS settled_total,
    COALESCE(p.settled_payment_count, 0) AS settled_payment_count
FROM orders AS o
LEFT JOIN item_totals AS i
    ON o.order_id = i.order_id
LEFT JOIN settled_payment_totals AS p
    ON o.order_id = p.order_id
ORDER BY o.order_id;

-- Each CTE has one row per order_id. Joining them therefore retains the
-- orders grain and avoids an item-by-payment fanout.


-- 3. CTEs can expose reconciliation checks.
WITH source_item_total AS (
    SELECT SUM(quantity * unit_price) AS amount
    FROM order_items
),
per_order_item_total AS (
    SELECT order_id, SUM(quantity * unit_price) AS amount
    FROM order_items
    GROUP BY order_id
),
aggregated_item_total AS (
    SELECT SUM(amount) AS amount
    FROM per_order_item_total
)
SELECT
    source_item_total.amount AS source_amount,
    aggregated_item_total.amount AS grouped_amount,
    source_item_total.amount - aggregated_item_total.amount AS difference
FROM source_item_total
CROSS JOIN aggregated_item_total;


-- 4. Use a CTE to make the output grain explicit before adding labels.
WITH customer_paid_metrics AS (
    SELECT
        customer_id,
        COUNT(*) AS paid_order_count,
        MIN(order_date) AS first_paid_order_date
    FROM orders
    WHERE status = 'paid'
      AND customer_id IS NOT NULL
    GROUP BY customer_id
)
SELECT
    c.customer_id,
    c.customer_name,
    COALESCE(m.paid_order_count, 0) AS paid_order_count,
    m.first_paid_order_date,
    CASE
        WHEN m.customer_id IS NULL THEN 'no paid orders'
        WHEN m.paid_order_count >= 2 THEN 'repeat customer'
        ELSE 'one paid order'
    END AS customer_group
FROM customers AS c
LEFT JOIN customer_paid_metrics AS m
    ON c.customer_id = m.customer_id
ORDER BY c.customer_id;


-- 5. Recursive CTE example: walk a small manager hierarchy.
-- VALUES is used so the example does not require another setup table.
WITH RECURSIVE organization(employee_id, manager_id, employee_name) AS (
    VALUES
        (1, NULL, 'Director'),
        (2, 1, 'Analytics Lead'),
        (3, 2, 'Analyst A'),
        (4, 2, 'Analyst B')
),
org_tree(employee_id, manager_id, employee_name, depth, path) AS (
    SELECT
        employee_id,
        manager_id,
        employee_name,
        0,
        CAST(employee_id AS TEXT)
    FROM organization
    WHERE manager_id IS NULL

    UNION ALL

    SELECT
        child.employee_id,
        child.manager_id,
        child.employee_name,
        parent.depth + 1,
        parent.path || '>' || child.employee_id
    FROM organization AS child
    JOIN org_tree AS parent
        ON child.manager_id = parent.employee_id
    WHERE parent.depth < 10
)
SELECT employee_id, manager_id, employee_name, depth, path
FROM org_tree
ORDER BY depth, employee_id;

-- Recursive CTEs are useful for hierarchies and graph-like relationships.
-- Cycles can cause non-termination; use cycle detection or a defensible
-- maximum depth when traversing untrusted relationships.


-- Important reminders
-- - CTE names exist for one statement, not the whole session.
-- - Use names that communicate the intermediate result's grain.
-- - A CTE is not inherently faster than a subquery; inspect execution plans
--   when performance matters.
-- - Recursive CTEs need termination logic and cycle awareness.
-- - Keep filtering and aggregation in the appropriate stage of the pipeline.
