# E-Commerce Sales Analysis using SQL

SQL project that extracts and analyses data from a custom-built e-commerce database (customers, products, orders, payments) to answer real business questions about sales, customers and products.

## Objective
Use SQL to query, join, summarise and optimise structured data, and turn the results into business insights.

## Tools
- **SQLite 3.46** (database)
- **DB Browser for SQLite 3.13** (running queries, screenshots)

## Database Design
6 tables, 900 orders (Jan 2025 to Nov 2026), 150 customers, 40 products.

| Table | Description |
|---|---|
| `customers` | customer details, city, state, signup date (phone can be NULL) |
| `categories` | 6 product categories |
| `products` | 40 products with price and category |
| `orders` | order date, status (Delivered / Shipped / Cancelled / Returned), discount (NULL = no coupon) |
| `order_items` | products, quantity and unit price in each order |
| `payments` | payment method and amount (cancelled orders have no payment) |

Primary keys, foreign keys and CHECK constraints are used. The data intentionally includes NULL values, customers with no orders and products never sold, so that NULL handling and different join types can be demonstrated.

**Revenue definition:** payments of orders with status `Delivered` or `Shipped`.

## Repository Structure
```
├── README.md
├── sql/
│   ├── 01_schema_and_data.sql      -- creates tables and loads data
│   ├── 02_analysis_queries.sql     -- 21 analysis queries
│   └── 03_views_and_indexes.sql    -- views, indexes, EXPLAIN comparison
├── database/ecommerce.db           -- ready-to-open SQLite database
├── data/                           -- CSV files of all tables
└── screenshots/                    -- query outputs
```

## How to Run
1. Open **DB Browser for SQLite** and open `database/ecommerce.db`
   (or create a new database and run `sql/01_schema_and_data.sql`).
2. Go to **Execute SQL**, open `sql/02_analysis_queries.sql`, select a query and press `Ctrl + Enter`.
3. Run `sql/03_views_and_indexes.sql` to create the views and indexes.

## SQL Concepts Covered

| Concept | Queries |
|---|---|
| SELECT, WHERE, ORDER BY, LIMIT | Q1, Q2 |
| GROUP BY, HAVING, aggregates (SUM, AVG, COUNT) | Q3 to Q6 |
| INNER JOIN (multi-table) | Q7, Q8 |
| LEFT JOIN, RIGHT JOIN | Q9, Q10, Q11 |
| Subqueries (scalar, IN, EXISTS, correlated) | Q12 to Q16 |
| ARPU (Average Revenue Per User) | Q17 |
| CTE and window functions (ROW_NUMBER, LAG) | Q18 to Q20 |
| NULL handling (IS NULL, COALESCE) | Q21 |
| Views | `vw_order_revenue`, `vw_customer_summary`, `vw_category_performance` |
| Indexes and query optimisation | EXPLAIN QUERY PLAN before and after |

## Key Insights
- **Total revenue** is ₹23.63 lakh from 137 paying customers; **ARPU is ₹17,244.75** per paying customer.
- **78%** of orders are delivered, **9%** are cancelled and about **6%** are returned.
- **UPI** is the most used payment method (366 transactions, about ₹10.7 lakh).
- **Electronics** is the top category by sales value (about ₹8.67 lakh).
- **Karnataka** leads in revenue (₹5.81 lakh), followed by Tamil Nadu and Maharashtra.
- Peak month is **August 2026** (₹1.97 lakh).
- **12 customers** registered but never ordered, and **2 products** were never sold: opportunities for targeted offers.
- Average discount is **10.34%** on coupon orders but only **5.22%** across all orders; this shows how NULL handling changes an average.

## Sample Outputs

### Top 10 most expensive products (SELECT, ORDER BY)
![Top products](screenshots/01_top_products.png)

### Monthly revenue trend (GROUP BY, SUM)
![Monthly revenue](screenshots/02_monthly_revenue.png)

### States with more than 15 customers (HAVING)
![HAVING](screenshots/03_having_states.png)

### Order details across 4 tables (INNER JOIN)
![Inner join](screenshots/04_inner_join_orders.png)

### Customers who never ordered (LEFT JOIN)
![Left join](screenshots/05_left_join_no_orders.png)

### Products never sold (RIGHT JOIN)
![Right join](screenshots/06_right_join_unsold.png)

### Customers spending above average (Subquery)
![Subquery](screenshots/07_subquery_above_avg.png)

### Average Revenue Per User (ARPU)
![ARPU](screenshots/08_arpu.png)

### Customer lifetime value (View)
![View](screenshots/09_view_customer_summary.png)

### Query optimisation with indexes
**Before index** (full table `SCAN`):

![Before index](screenshots/10_explain_before_index.png)

**After index** (`SEARCH ... USING INDEX`):

![After index](screenshots/11_explain_after_index.png)

## Author
**Karthiga B S**
[LinkedIn](https://www.linkedin.com/in/karthiga-bs) | [GitHub](https://github.com/karthiga1207)
