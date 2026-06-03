CREATE DATABASE shop_db;

CREATE SCHEMA IF NOT EXISTS shop;

SET search_path TO shop;

DROP VIEW IF EXISTS v_customer_city;
DROP VIEW IF EXISTS v_product_revenue;
DROP VIEW IF EXISTS v_top_customers;

DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE customers (
                           customer_id SERIAL PRIMARY KEY,
                           full_name VARCHAR(100),
                           email VARCHAR(100) UNIQUE,
                           city VARCHAR(50)
);

CREATE TABLE products (
                          product_id SERIAL PRIMARY KEY,
                          product_name VARCHAR(100),
                          category TEXT[],
                          price NUMERIC(10,2)
);

CREATE TABLE orders (
                        order_id SERIAL PRIMARY KEY,
                        customer_id INT REFERENCES customers(customer_id),
                        product_id INT REFERENCES products(product_id),
                        order_date DATE,
                        quantity INT
);


INSERT INTO customers (full_name, email, city)
VALUES
    ('Nguyễn Văn A', 'nguyenvana@gmail.com', 'Hà Nội'),
    ('Trần Thị B', 'tranthib@gmail.com', 'Đà Nẵng'),
    ('Lê Văn C', 'levanc@gmail.com', 'Hồ Chí Minh'),
    ('Phạm Thị D', 'phamthid@gmail.com', 'Hà Nội'),
    ('Hoàng Văn E', 'hoangvane@gmail.com', 'Cần Thơ');

INSERT INTO products (product_name, category, price)
VALUES
    ('Laptop Dell', ARRAY['Electronics', 'Computer'], 900),
    ('IPhone 15', ARRAY['Electronics', 'Phone'], 1200),
    ('Bàn học gỗ', ARRAY['Furniture', 'Study'], 300),
    ('Ghế xoay', ARRAY['Furniture', 'Office'], 250),
    ('Tai nghe Bluetooth', ARRAY['Electronics', 'Accessory'], 80);

INSERT INTO orders (customer_id, product_id, order_date, quantity)
VALUES
    (1, 1, '2025-01-05', 1),
    (2, 2, '2025-01-10', 1),
    (3, 3, '2025-01-15', 2),
    (4, 4, '2025-02-01', 3),
    (5, 5, '2025-02-10', 5),
    (1, 1, '2025-02-15', 2),
    (2, 5, '2025-03-01', 4),
    (3, 2, '2025-03-05', 1),
    (4, 3, '2025-03-10', 2),
    (5, 4, '2025-03-15', 3);

ANALYZE customers;
ANALYZE products;
ANALYZE orders;

EXPLAIN ANALYZE
SELECT *
FROM customers
WHERE email = 'nguyenvana@gmail.com';

EXPLAIN ANALYZE
SELECT *
FROM customers
WHERE city = 'Hà Nội';

EXPLAIN ANALYZE
SELECT *
FROM products
WHERE category @> ARRAY['Electronics'];

EXPLAIN ANALYZE
SELECT *
FROM products
WHERE price BETWEEN 500 AND 1000;

CREATE INDEX idx_customers_email_btree
    ON customers(email);

CREATE INDEX idx_customers_city_hash
    ON customers
    USING HASH(city);

CREATE INDEX idx_products_category_gin
    ON products
    USING GIN(category);

CREATE INDEX idx_products_price_gist
    ON products
    USING GiST(price);

ANALYZE customers;
ANALYZE products;



EXPLAIN ANALYZE
SELECT *
FROM customers
WHERE email = 'nguyenvana@gmail.com';

EXPLAIN ANALYZE
SELECT *
FROM customers
WHERE city = 'Hà Nội';

EXPLAIN ANALYZE
SELECT *
FROM products
WHERE category @> ARRAY['Electronics'];

EXPLAIN ANALYZE
SELECT *
FROM products
WHERE price BETWEEN 500 AND 1000;


CREATE INDEX idx_orders_order_date
    ON orders(order_date);

CLUSTER orders
USING idx_orders_order_date;

ANALYZE orders;

EXPLAIN ANALYZE
SELECT *
FROM orders
ORDER BY order_date DESC;

CREATE VIEW v_top_customers AS
SELECT
    c.customer_id,
    c.full_name,
    SUM(o.quantity) AS total_quantity,
    SUM(o.quantity * p.price) AS total_spent
FROM customers AS c
         JOIN orders AS o
              ON c.customer_id = o.customer_id
         JOIN products AS p
              ON o.product_id = p.product_id
GROUP BY
    c.customer_id,
    c.full_name
ORDER BY total_spent DESC;

SELECT *
FROM v_top_customers
         LIMIT 3;

CREATE VIEW v_product_revenue AS
SELECT
    p.product_id,
    p.product_name,
    SUM(o.quantity) AS total_quantity,
    SUM(o.quantity * p.price) AS total_revenue
FROM products AS p
         JOIN orders AS o
              ON p.product_id = o.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY total_revenue DESC;

SELECT *
FROM v_product_revenue;


CREATE VIEW v_customer_city AS
SELECT
    customer_id,
    full_name,
    city
FROM customers
WITH CHECK OPTION;

SELECT *
FROM v_customer_city;

UPDATE v_customer_city
SET city = 'Hải Phòng'
WHERE customer_id = 1;

SELECT *
FROM v_customer_city
WHERE customer_id = 1;

SELECT *
FROM customers
WHERE customer_id = 1;

SELECT
    schemaname,
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'shop'
ORDER BY tablename, indexname;
