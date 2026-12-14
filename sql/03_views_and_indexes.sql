-- ============================================================
-- E-Commerce Sales Analysis : VIEWS and INDEXES (SQLite)
-- Run this file AFTER 01_schema_and_data.sql
-- ============================================================


-- ############################################################
-- SECTION D : VIEWS (reusable queries for analysis)
-- ############################################################

-- View 1: one row per completed order with customer and payment info
DROP VIEW IF EXISTS vw_order_revenue;
CREATE VIEW vw_order_revenue AS
SELECT o.order_id,
       o.order_date,
       strftime('%Y-%m', o.order_date)      AS order_month,
       o.customer_id,
       c.first_name || ' ' || c.last_name    AS customer_name,
       c.city,
       c.state,
       o.status,
       p.payment_method,
       p.amount                              AS revenue
FROM   orders    o
JOIN   customers c ON c.customer_id = o.customer_id
JOIN   payments  p ON p.order_id    = o.order_id
WHERE  o.status IN ('Delivered', 'Shipped');


-- View 2: customer lifetime value summary (built on top of View 1)
DROP VIEW IF EXISTS vw_customer_summary;
CREATE VIEW vw_customer_summary AS
SELECT customer_id,
       customer_name,
       city,
       COUNT(order_id)            AS total_orders,
       ROUND(SUM(revenue), 2)     AS total_spent,
       ROUND(AVG(revenue), 2)     AS avg_order_value,
       MIN(order_date)            AS first_order_date,
       MAX(order_date)            AS last_order_date
FROM   vw_order_revenue
GROUP  BY customer_id, customer_name, city;


-- View 3: category performance
DROP VIEW IF EXISTS vw_category_performance;
CREATE VIEW vw_category_performance AS
SELECT cat.category_name,
       COUNT(DISTINCT o.order_id)                  AS orders,
       SUM(oi.quantity)                            AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price), 2)  AS sales_value
FROM   order_items oi
JOIN   orders     o   ON o.order_id      = oi.order_id
JOIN   products   pr  ON pr.product_id   = oi.product_id
JOIN   categories cat ON cat.category_id = pr.category_id
WHERE  o.status IN ('Delivered', 'Shipped')
GROUP  BY cat.category_name;


-- ---- Using the views ----

-- D1. Top 10 customers by lifetime value
SELECT * FROM vw_customer_summary
ORDER  BY total_spent DESC
LIMIT  10;

-- D2. Revenue by state (from View 1)
SELECT state,
       COUNT(*)                AS orders,
       ROUND(SUM(revenue), 2)  AS revenue
FROM   vw_order_revenue
GROUP  BY state
ORDER  BY revenue DESC;

-- D3. Category performance (from View 3)
SELECT * FROM vw_category_performance
ORDER  BY sales_value DESC;


-- ############################################################
-- SECTION E : INDEXES AND QUERY OPTIMISATION
-- ############################################################

-- Reset so the demo can be repeated
DROP INDEX IF EXISTS idx_orders_customer_id;
DROP INDEX IF EXISTS idx_order_items_order_id;
DROP INDEX IF EXISTS idx_order_items_product_id;
DROP INDEX IF EXISTS idx_orders_order_date;

-- E1. BEFORE index : the plan shows SCAN (reads every row of the table)
EXPLAIN QUERY PLAN
SELECT * FROM orders WHERE customer_id = 42;

-- E2. Create the indexes on columns used in JOIN / WHERE / ORDER BY
CREATE INDEX idx_orders_customer_id     ON orders(customer_id);
CREATE INDEX idx_order_items_order_id   ON order_items(order_id);
CREATE INDEX idx_order_items_product_id ON order_items(product_id);
CREATE INDEX idx_orders_order_date      ON orders(order_date);

-- E3. AFTER index : the plan now shows SEARCH ... USING INDEX (jumps straight to the rows)
EXPLAIN QUERY PLAN
SELECT * FROM orders WHERE customer_id = 42;

-- E4. A JOIN query also uses the new indexes
EXPLAIN QUERY PLAN
SELECT o.order_id, oi.product_id, oi.quantity
FROM   orders o
JOIN   order_items oi ON oi.order_id = o.order_id
WHERE  o.customer_id = 42;

-- E5. Confirm the indexes exist
SELECT name AS index_name, tbl_name AS table_name
FROM   sqlite_master
WHERE  type = 'index' AND name LIKE 'idx_%';
