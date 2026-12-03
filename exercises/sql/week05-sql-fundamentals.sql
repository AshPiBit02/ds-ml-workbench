-- Week 5 SQL fundamentals practice dataset and questions
--
-- SQLite setup:
--   sqlite3 week05-practice.db < exercises/sql/week05-sql-fundamentals.sql
--
-- This script resets only the local practice table named week05_orders.
-- Do not run it against a database containing real or valuable data.
--
-- Data grain: one row per order.
-- discount_pct is a fraction: 0.10 means a 10% discount.
-- NULL order_date, customer_id, region, and discount_pct values are
-- intentional practice cases, not necessarily errors.

DROP TABLE IF EXISTS week05_orders;

CREATE TABLE week05_orders (
    order_id INTEGER PRIMARY KEY,
    order_date TEXT,
    customer_id TEXT,
    region TEXT,
    category TEXT NOT NULL,
    product TEXT NOT NULL,
    quantity INTEGER,
    unit_price REAL NOT NULL,
    discount_pct REAL,
    status TEXT NOT NULL
);

INSERT INTO week05_orders (
    order_id,
    order_date,
    customer_id,
    region,
    category,
    product,
    quantity,
    unit_price,
    discount_pct,
    status
) VALUES
    (1001, '2026-01-03', 'C001', 'North', 'Electronics', 'Headphones', 2, 45.00, 0.10, 'paid'),
    (1002, '2026-01-04', 'C002', 'South', 'Home', 'Kettle', 1, 70.00, NULL, 'paid'),
    (1003, '2026-01-08', 'C003', 'East', 'Stationery', 'Notebook', 10, 3.00, 0.00, 'paid'),
    (1004, '2026-01-11', 'C001', 'North', 'Electronics', 'Mouse', 3, 25.00, 0.05, 'paid'),
    (1005, '2026-01-13', 'C004', 'West', 'Home', 'Lamp', 2, 35.00, 0.15, 'pending'),
    (1006, NULL, NULL, 'North', 'Stationery', 'Pen', 20, 1.00, NULL, 'paid'),
    (1007, '2026-01-20', 'C002', 'South', 'Electronics', 'Headphones', 1, 45.00, 0.10, 'refunded'),
    (1008, '2026-01-24', 'C005', 'East', 'Home', 'Kettle', 2, 70.00, 0.05, 'paid'),
    (1009, '2026-02-02', 'C003', 'East', 'Stationery', 'Notebook', 5, 3.00, 0.00, 'cancelled'),
    (1010, '2026-02-05', 'C006', 'West', 'Electronics', 'Monitor', 1, 220.00, 0.10, 'paid'),
    (1011, '2026-02-07', 'C001', 'North', 'Home', 'Lamp', 1, 35.00, NULL, 'paid'),
    (1012, '2026-02-12', 'C007', 'South', 'Stationery', 'Pen', 15, 1.00, 0.00, 'paid'),
    (1013, '2026-02-15', 'C008', NULL, 'Electronics', 'Mouse', 2, 25.00, 0.20, 'paid'),
    (1014, '2026-02-20', 'C005', 'East', 'Home', 'Kettle', 1, 70.00, 0.00, 'pending'),
    (1015, '2026-03-01', 'C002', 'South', 'Electronics', 'Monitor', 1, 220.00, 0.15, 'paid'),
    (1016, '2026-03-05', 'C009', 'West', 'Stationery', 'Notebook', 7, 3.00, NULL, 'paid'),
    (1017, '2026-03-09', 'C010', 'North', 'Electronics', 'Headphones', 1, 45.00, 0.00, 'paid'),
    (1018, '2026-03-11', 'C010', 'East', 'Home', 'Lamp', 1, 35.00, 0.10, 'paid'),
    (1019, '2026-03-14', 'C011', 'South', 'Home', 'Kettle', 1, 70.00, 0.05, 'returned'),
    (1020, '2026-03-18', 'C001', 'North', 'Stationery', 'Pen', 30, 1.00, 0.00, 'paid');

-- Check the data loaded before beginning:
SELECT COUNT(*) AS order_rows FROM week05_orders;
SELECT * FROM week05_orders ORDER BY order_id;

-- Practice instructions
-- Use this same raw table for every question. Unless a question says
-- otherwise, do not assume that pending, cancelled, refunded, or returned
-- orders count as completed sales. State the status rule used.
--
-- Suggested workflow: save each answer query separately, check its row
-- grain, and compare totals against hand calculations on a few rows.

-- BASIC — Questions 1-3 (15%)

-- 1. List order_id, order_date, product, quantity, unit_price, and status
--    for every order. Sort by order_id ascending.
-- Suggested commit: Practice: SQL select and order raw orders

-- 2. Find paid orders with a unit_price greater than 50. Return the order ID,
--    product, unit price, and region, sorted from most expensive to cheapest.
-- Suggested commit: Practice: SQL filter and sort qualifying orders

-- 3. For each order, calculate gross_amount as quantity * unit_price.
--    Add a second expression that applies discount_pct when it is present
--    and treats a missing discount as zero. Keep the two calculations
--    separate so their assumptions can be compared.
-- Suggested commit: Practice: SQL calculate order amounts and defaults

-- INTERMEDIATE AND REAL-WORLD — Questions 4-15 (60%)

-- 4. A manager needs a queue of orders requiring attention. Return pending,
--    cancelled, refunded, and returned orders, with a CASE expression that
--    maps each status to "awaiting", "not a sale", or "review". Explain why
--    the CASE branches must be ordered deliberately.
-- Suggested commit: Practice: SQL classify order statuses with case

-- 5. Find orders with a missing order_date, customer_id, region, or
--    discount_pct. Return a separate flag for each missing field rather
--    than dropping those rows.
-- Suggested commit: Practice: SQL identify missing order attributes

-- 6. A report should include paid orders from January and February 2026.
--    Filter by date range and status. Explain how an inclusive upper date
--    bound behaves when order_date contains date-only text.
-- Suggested commit: Practice: SQL filter paid orders by date range

-- 7. Return paid orders with either a NULL discount or a discount of zero.
--    Explain why discount_pct = NULL does not select missing discounts.
-- Suggested commit: Practice: SQL filter zero and missing discounts

-- 8. Count total orders, orders with a known customer_id, and distinct
--    known customers. Compare COUNT(*) with COUNT(customer_id).
-- Suggested commit: Practice: SQL compare row and column counts

-- 9. Calculate order counts and gross revenue by status. Include all
--    statuses, and sort from the status with the most orders to the least.
--    Check totals against a count of the raw table.
-- Suggested commit: Practice: SQL aggregate orders by status

-- 10. For each region, calculate order count and gross revenue. Keep the
--     unknown-region group visible instead of silently excluding it.
-- Suggested commit: Practice: SQL summarize sales by region

-- 11. Find categories with at least four orders. Return order count,
--     units sold, and gross revenue; filter groups using HAVING.
-- Suggested commit: Practice: SQL filter category groups with having

-- 12. Show only regions where paid gross revenue exceeds 150. Filter
--     individual rows before grouping, then filter grouped results.
--     Describe which condition belongs in WHERE and which in HAVING.
-- Suggested commit: Practice: SQL distinguish where and having

-- 13. Build a monthly report with order count, paid order count, and paid
--     gross revenue. Exclude rows with missing dates from month groups, and
--     report their count separately.
-- Suggested commit: Practice: SQL build monthly conditional aggregates

-- 14. For each category, calculate total units, average unit price, and
--     number of distinct known customers among paid orders. Explain how
--     missing customer IDs affect the distinct-customer count.
-- Suggested commit: Practice: SQL analyze category sales and customers

-- 15. Find the top three products by paid gross revenue. Group by product,
--     sort revenue descending, and use a deterministic tie-breaker.
--     Confirm whether grouping by product alone is appropriate if product
--     names are not globally unique.
-- Suggested commit: Practice: SQL rank products by paid revenue

-- ADVANCED — Questions 16-20 (25%)

-- 16. Create an order-level sales report with gross amount, effective
--     discount, net amount, and a revenue-eligibility label. Define how
--     NULL quantity, NULL discount, pending, cancelled, refunded, and
--     returned statuses should affect each output.
-- Suggested commit: Practice: SQL build order-level revenue classification

-- 17. Produce one row per month and status, including order count and gross
--     amount. Then add a monthly total row or equivalent monthly total
--     metric. Ensure missing order dates are accounted for separately.
-- Suggested commit: Practice: SQL compare monthly status and total revenue

-- 18. Identify regions whose paid revenue is above the overall average
--     paid revenue per region. Decide how to treat the NULL region and
--     ensure the comparison uses the intended average denominator.
-- Suggested commit: Practice: SQL compare region revenue to overall average

-- 19. Find customers with at least two paid orders and calculate each
--     customer's paid order count, gross revenue, and average order value.
--     Exclude unknown customer IDs and explain why filtering must happen
--     before grouping.
-- Suggested commit: Practice: SQL analyze repeat-customer value

-- 20. Write a compact sales-quality report with one row per status and
--     metrics for order count, missing dates, unknown customers, gross
--     amount, and paid revenue. Add a final reconciliation proving that
--     status counts sum to the source row count.
-- Suggested commit: Practice: SQL create sales quality reconciliation
