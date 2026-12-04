CREATE TABLE orders_basic (
    order_id INT PRIMARY KEY,
    order_date DATE,
    customer_id VARCHAR(10),
    product VARCHAR(50),
    quantity INT,
    unit_price DECIMAL(10, 2),
    status VARCHAR(20)
);

INSERT INTO orders_basic (order_id, order_date, customer_id, product, quantity, unit_price, status) VALUES
(101, '2026-01-03', 'C01', 'Notebook', 3, 4.00, 'paid'),
(102, '2026-01-05', 'C02', 'Backpack', 1, 48.00, 'pending'),
(103, '2026-01-08', 'C01', 'Pen', 10, 1.50, 'paid'),
(104, '2026-01-12', 'C03', 'Backpack', 2, 48.00, 'refunded'),
(105, '2026-02-02', 'C04', 'Notebook', 5, 4.00, 'paid'),
(106, '2026-02-04', 'C02', 'Pen', 20, 1.50, 'cancelled'),
(107, '2026-02-10', 'C05', 'Backpack', 1, 48.00, 'paid'),
(108, '2026-02-11', 'C01', 'Notebook', 2, 4.00, 'paid');

SELECT * FROM orders_basic;