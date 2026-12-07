-- Week 6 joins, subqueries, CTEs, and date analysis
--
-- Run with Python's sqlite3 module, DB Browser for SQLite, or the sqlite3 CLI.
-- Example CLI command:
--   sqlite3 week06-practice.db < exercises/sql/week06-joins-subqueries-ctes.sql
--
-- The tables are intentionally seeded with relationship issues for practice:
-- - C006 has no orders.
-- - order 1008 references unknown customer C999.
-- - order 1007 has a missing order date.
-- - order 1001 has multiple items and multiple payment rows.
-- - one order item references an unknown product.
-- - one payment references an unknown order.
--
-- No foreign-key constraints are declared so unmatched records can be loaded
-- and investigated. Real schemas should enforce appropriate constraints.

DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id TEXT PRIMARY KEY,
    customer_name TEXT NOT NULL,
    region TEXT,
    signup_date TEXT
);

CREATE TABLE products (
    product_id TEXT PRIMARY KEY,
    product_name TEXT NOT NULL,
    category TEXT NOT NULL,
    list_price REAL NOT NULL
);

CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    customer_id TEXT,
    order_date TEXT,
    status TEXT NOT NULL
);

CREATE TABLE order_items (
    item_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL,
    product_id TEXT,
    quantity INTEGER NOT NULL,
    unit_price REAL NOT NULL
);

CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL,
    payment_date TEXT,
    amount REAL NOT NULL,
    payment_status TEXT NOT NULL
);

INSERT INTO customers (customer_id, customer_name, region, signup_date) VALUES
    ('C001', 'Asha', 'North', '2025-11-12'),
    ('C002', 'Ravi', 'South', '2025-12-03'),
    ('C003', 'Mina', 'North', '2026-01-05'),
    ('C004', 'Noah', 'West', '2026-01-20'),
    ('C005', 'Lina', NULL, '2026-02-01'),
    ('C006', 'Omar', 'East', '2026-02-14');

INSERT INTO products (product_id, product_name, category, list_price) VALUES
    ('P01', 'Notebook', 'Stationery', 4.00),
    ('P02', 'Pen Set', 'Stationery', 8.00),
    ('P03', 'Desk Lamp', 'Home', 35.00),
    ('P04', 'Headphones', 'Electronics', 50.00),
    ('P05', 'Monitor', 'Electronics', 220.00),
    ('P06', 'Travel Mug', 'Home', 18.00);

INSERT INTO orders (order_id, customer_id, order_date, status) VALUES
    (1001, 'C001', '2026-01-03', 'paid'),
    (1002, 'C002', '2026-01-05', 'paid'),
    (1003, 'C001', '2026-01-12', 'pending'),
    (1004, 'C003', '2026-02-02', 'paid'),
    (1005, 'C004', '2026-02-10', 'cancelled'),
    (1006, 'C002', '2026-02-15', 'paid'),
    (1007, 'C005', NULL, 'paid'),
    (1008, 'C999', '2026-03-04', 'paid');

INSERT INTO order_items (item_id, order_id, product_id, quantity, unit_price) VALUES
    (1, 1001, 'P01', 3, 4.00),
    (2, 1001, 'P04', 1, 48.00),
    (3, 1002, 'P03', 2, 35.00),
    (4, 1003, 'P02', 2, 8.00),
    (5, 1004, 'P05', 1, 210.00),
    (6, 1004, 'P06', 2, 18.00),
    (7, 1005, 'P03', 1, 35.00),
    (8, 1006, 'P04', 2, 50.00),
    (9, 1007, 'P99', 1, 12.00),
    (10, 1008, 'P01', 5, 4.00);

INSERT INTO payments (payment_id, order_id, payment_date, amount, payment_status) VALUES
    (501, 1001, '2026-01-03', 30.00, 'settled'),
    (502, 1001, '2026-01-04', 30.00, 'settled'),
    (503, 1002, '2026-01-05', 70.00, 'settled'),
    (504, 1003, '2026-01-12', 16.00, 'pending'),
    (505, 1004, '2026-02-02', 246.00, 'settled'),
    (506, 1005, '2026-02-10', 35.00, 'void'),
    (507, 1006, '2026-02-15', 100.00, 'settled'),
    (508, 1007, NULL, 12.00, 'settled'),
    (509, 9999, '2026-03-05', 25.00, 'settled');

-- Initial table sizes for hand-checking and reconciliation.
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'payments', COUNT(*) FROM payments;

-- Recommended starting checks:
-- - Count rows and distinct keys in every table.
-- - Find orders whose customer_id has no customer match.
-- - Find order_items whose product_id has no product match.
-- - Find payments whose order_id has no order match.
-- - Compare order and item totals before combining both tables.
-- - Inspect order 1001 before joining items and payments together.
