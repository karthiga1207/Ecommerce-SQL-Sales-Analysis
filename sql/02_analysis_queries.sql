-- ============================================================
-- E-Commerce Sales Analysis using SQL (SQLite)
-- Database : ecommerce.db  (see 01_schema_and_data.sql)
-- Tables   : customers, categories, products, orders, order_items, payments
--
-- Business rule used in revenue queries:
--   Revenue = payments.amount of orders with status 'Delivered' or 'Shipped'
--   (Cancelled orders have no payment, Returned orders are refunded)
-- ============================================================


-- ############################################################
-- SECTION A : SELECT, WHERE, ORDER BY, GROUP BY
-- ############################################################

-- Q1. Which are the 10 most expensive products in the catalogue?
-- (SELECT + ORDER BY + LIMIT)
SELECT product_id, product_name, price
FROM   products
ORDER  BY price DESC
LIMIT  10;


-- Q2. Which Tamil Nadu customers signed up in 2025?
-- (WHERE with AND, BETWEEN)
SELECT customer_id,
       first_name || ' ' || last_name AS customer_name,
       city,
       signup_date
FROM   customers
WHERE  state = 'Tamil Nadu'
  AND  signup_date BETWEEN '2025-01-01' AND '2025-12-31'
ORDER  BY signup_date;


-- Q3. How are orders distributed by status, and what is each status's share?
-- (GROUP BY + COUNT + subquery for the total)
SELECT status,
       COUNT(*) AS total_orders,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 2) AS pct_of_orders
FROM   orders
GROUP  BY status
ORDER  BY total_orders DESC;


-- Q4. What is the monthly revenue trend?
-- (GROUP BY on a date function + SUM + COUNT)
SELECT strftime('%Y-%m', o.order_date) AS order_month,
       COUNT(o.order_id)               AS orders,
       ROUND(SUM(p.amount), 2)         AS revenue
FROM   orders   o
JOIN   payments p ON p.order_id = o.order_id
WHERE  o.status IN ('Delivered', 'Shipped')
GROUP  BY order_month
ORDER  BY order_month;


-- Q5. Which payment method brings the most revenue?
-- (GROUP BY + SUM + AVG + COUNT)
SELECT payment_method,
       COUNT(*)                AS transactions,
       ROUND(SUM(amount), 2)   AS total_revenue,
       ROUND(AVG(amount), 2)   AS avg_order_value
FROM   payments
GROUP  BY payment_method
ORDER  BY total_revenue DESC;


-- Q6. Which states have more than 15 customers?
-- (GROUP BY + HAVING : HAVING filters groups, WHERE filters rows)
SELECT state,
       COUNT(*) AS total_customers
FROM   customers
GROUP  BY state
HAVING COUNT(*) > 15
ORDER  BY total_customers DESC;


-- ############################################################
-- SECTION B : JOINS (INNER, LEFT, RIGHT)
-- ############################################################

-- Q7. Show the 15 most recent order lines with customer, product and line total.
-- (INNER JOIN across 4 tables)
SELECT o.order_id,
       o.order_date,
       c.first_name || ' ' || c.last_name AS customer_name,
       pr.product_name,
       oi.quantity,
       oi.unit_price,
       oi.quantity * oi.unit_price        AS line_total
FROM   orders      o
INNER  JOIN customers   c  ON c.customer_id = o.customer_id
INNER  JOIN order_items oi ON oi.order_id   = o.order_id
INNER  JOIN products    pr ON pr.product_id = oi.product_id
ORDER  BY o.order_date DESC, o.order_id DESC
LIMIT  15;


-- Q8. Which product categories generate the most sales?
-- (INNER JOIN across 4 tables + GROUP BY + SUM)
SELECT cat.category_name,
       SUM(oi.quantity)                          AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS sales_value
FROM   order_items oi
INNER  JOIN orders     o   ON o.order_id     = oi.order_id
INNER  JOIN products   pr  ON pr.product_id  = oi.product_id
INNER  JOIN categories cat ON cat.category_id = pr.category_id
WHERE  o.status IN ('Delivered', 'Shipped')
GROUP  BY cat.category_name
ORDER  BY sales_value DESC;


-- Q9. Which customers have registered but never placed an order?
-- (LEFT JOIN + IS NULL  ->  "find missing matches")
SELECT c.customer_id,
       c.first_name || ' ' || c.last_name AS customer_name,
       c.city,
       c.signup_date
FROM   customers c
LEFT   JOIN orders o ON o.customer_id = c.customer_id
WHERE  o.order_id IS NULL
ORDER  BY c.signup_date;


-- Q10. Which products have never been sold?
-- (RIGHT JOIN + IS NULL : keeps ALL products, even with no matching order_items)
SELECT pr.product_id,
       pr.product_name,
       pr.price
FROM   order_items oi
RIGHT  JOIN products pr ON pr.product_id = oi.product_id
WHERE  oi.order_item_id IS NULL;


-- Q11. Which orders have no payment, and why?
-- (LEFT JOIN + IS NULL + GROUP BY)
SELECT o.status,
       COUNT(*) AS orders_without_payment
FROM   orders o
LEFT   JOIN payments p ON p.order_id = o.order_id
WHERE  p.payment_id IS NULL
GROUP  BY o.status;


-- ############################################################
-- SECTION C : SUBQUERIES, AGGREGATES, WINDOW FUNCTIONS, NULL HANDLING
-- ############################################################

-- Q12. Which products are priced above the overall average price?
-- (Scalar subquery in WHERE + AVG)
SELECT product_name,
       price,
       (SELECT ROUND(AVG(price), 2) FROM products) AS avg_price
FROM   products
WHERE  price > (SELECT AVG(price) FROM products)
ORDER  BY price DESC;


-- Q13. Which customers spend more than the average customer? (Top 10)
-- (Subquery inside HAVING, with a derived table for per-customer totals)
SELECT c.customer_id,
       c.first_name || ' ' || c.last_name AS customer_name,
       COUNT(o.order_id)                  AS orders,
       ROUND(SUM(p.amount), 2)            AS total_spent
FROM   customers c
JOIN   orders   o ON o.customer_id = c.customer_id
JOIN   payments p ON p.order_id    = o.order_id
WHERE  o.status IN ('Delivered', 'Shipped')
GROUP  BY c.customer_id
HAVING SUM(p.amount) > (
           SELECT AVG(cust_total)
           FROM  (SELECT SUM(p2.amount) AS cust_total
                  FROM   orders o2
                  JOIN   payments p2 ON p2.order_id = o2.order_id
                  WHERE  o2.status IN ('Delivered', 'Shipped')
                  GROUP  BY o2.customer_id)
       )
ORDER  BY total_spent DESC
LIMIT  10;


-- Q14. Which customers have bought at least one Electronics product?
-- (Nested subqueries with IN)
SELECT customer_id,
       first_name || ' ' || last_name AS customer_name,
       city
FROM   customers
WHERE  customer_id IN (
           SELECT o.customer_id
           FROM   orders o
           WHERE  o.order_id IN (
                      SELECT oi.order_id
                      FROM   order_items oi
                      WHERE  oi.product_id IN (
                                 SELECT product_id
                                 FROM   products
                                 WHERE  category_id = (SELECT category_id
                                                       FROM   categories
                                                       WHERE  category_name = 'Electronics')
                             )
                  )
       )
ORDER  BY customer_id
LIMIT  15;


-- Q15. Which customers have had at least one order returned?
-- (EXISTS : stops at the first match, so it is fast)
SELECT c.customer_id,
       c.first_name || ' ' || c.last_name AS customer_name,
       c.city
FROM   customers c
WHERE  EXISTS (SELECT 1
               FROM   orders o
               WHERE  o.customer_id = c.customer_id
                 AND  o.status = 'Returned')
ORDER  BY c.customer_id
LIMIT  15;


-- Q16. Which products are priced above the average of THEIR OWN category?
-- (Correlated subquery : the inner query depends on the outer row)
SELECT pr.product_name,
       cat.category_name,
       pr.price,
       ROUND((SELECT AVG(p2.price)
              FROM   products p2
              WHERE  p2.category_id = pr.category_id), 2) AS category_avg_price
FROM   products pr
JOIN   categories cat ON cat.category_id = pr.category_id
WHERE  pr.price > (SELECT AVG(p2.price)
                   FROM   products p2
                   WHERE  p2.category_id = pr.category_id)
ORDER  BY cat.category_name, pr.price DESC;


-- Q17. What is the Average Revenue Per User (ARPU)?
-- (SUM, COUNT DISTINCT, AVG logic : revenue / users)
SELECT ROUND(SUM(p.amount), 2)                                         AS total_revenue,
       COUNT(DISTINCT o.customer_id)                                   AS paying_customers,
       ROUND(SUM(p.amount) / COUNT(DISTINCT o.customer_id), 2)         AS arpu_paying_users,
       ROUND(SUM(p.amount) / (SELECT COUNT(*) FROM customers), 2)      AS arpu_all_registered_users
FROM   orders   o
JOIN   payments p ON p.order_id = o.order_id
WHERE  o.status IN ('Delivered', 'Shipped');


-- Q18. What are the top 3 best-selling products in each category?
-- (CTE + window function ROW_NUMBER with PARTITION BY)
WITH product_sales AS (
    SELECT cat.category_name,
           pr.product_name,
           SUM(oi.quantity) AS units_sold
    FROM   order_items oi
    JOIN   orders     o   ON o.order_id      = oi.order_id
    JOIN   products   pr  ON pr.product_id   = oi.product_id
    JOIN   categories cat ON cat.category_id = pr.category_id
    WHERE  o.status IN ('Delivered', 'Shipped')
    GROUP  BY cat.category_name, pr.product_name
),
ranked AS (
    SELECT category_name, product_name, units_sold,
           ROW_NUMBER() OVER (PARTITION BY category_name ORDER BY units_sold DESC) AS rank_in_category
    FROM   product_sales
)
SELECT category_name, product_name, units_sold, rank_in_category
FROM   ranked
WHERE  rank_in_category <= 3
ORDER  BY category_name, rank_in_category;


-- Q19. What share of customers are repeat buyers vs one-time buyers?
-- (CTE + CASE + percentage)
WITH customer_orders AS (
    SELECT customer_id, COUNT(*) AS order_count
    FROM   orders
    WHERE  status IN ('Delivered', 'Shipped')
    GROUP  BY customer_id
)
SELECT CASE WHEN order_count = 1 THEN 'One-time customer'
            ELSE 'Repeat customer' END                                   AS customer_type,
       COUNT(*)                                                          AS customers,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM customer_orders), 2) AS pct_of_customers
FROM   customer_orders
GROUP  BY customer_type;


-- Q20. How is revenue growing month over month?
-- (CTE + LAG window function)
WITH monthly AS (
    SELECT strftime('%Y-%m', o.order_date) AS order_month,
           SUM(p.amount)                   AS revenue
    FROM   orders   o
    JOIN   payments p ON p.order_id = o.order_id
    WHERE  o.status IN ('Delivered', 'Shipped')
    GROUP  BY order_month
)
SELECT order_month,
       ROUND(revenue, 2)                                         AS revenue,
       ROUND(LAG(revenue) OVER (ORDER BY order_month), 2)        AS previous_month,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY order_month)) * 100.0
             / LAG(revenue) OVER (ORDER BY order_month), 2)      AS growth_pct
FROM   monthly
ORDER  BY order_month;


-- Q21a. How many customers have a missing phone number?
-- (COUNT(*) counts all rows, COUNT(column) ignores NULLs)
SELECT COUNT(*)                AS total_customers,
       COUNT(phone)            AS with_phone,
       COUNT(*) - COUNT(phone) AS missing_phone
FROM   customers;


-- Q21b. Show customers with missing phone numbers, with a friendly label.
-- (IS NULL + COALESCE : never use "= NULL", it never matches)
SELECT customer_id,
       first_name || ' ' || last_name    AS customer_name,
       COALESCE(phone, 'Not provided')   AS phone
FROM   customers
WHERE  phone IS NULL
ORDER  BY customer_id
LIMIT  10;


-- Q21c. NULL pitfall : the average discount changes depending on how NULL is treated.
-- (AVG ignores NULLs, COALESCE turns "no coupon" into 0%)
SELECT COUNT(*)                                  AS total_orders,
       COUNT(discount_pct)                       AS orders_with_coupon,
       ROUND(AVG(discount_pct), 2)               AS avg_discount_coupon_orders_only,
       ROUND(AVG(COALESCE(discount_pct, 0)), 2)  AS avg_discount_all_orders
FROM   orders;

