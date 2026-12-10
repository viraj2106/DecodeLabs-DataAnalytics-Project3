-- ============================================================
-- DecodeLabs | Data Analytics | Project 3: SQL Data Analysis
-- Database : SQLite  (table: orders, 1,200 rows, 14 columns)
-- Columns  : OrderID, Date, CustomerID, Product, Quantity, UnitPrice,
--            ShippingAddress, PaymentMethod, OrderStatus, TrackingNumber,
--            ItemsInCart, CouponCode, ReferralSource, TotalPrice
-- ============================================================


-- ############################################################
-- SECTION A: SELECT BASICS
-- ############################################################

-- Q1: Preview the table
-- Business question: What does the raw data look like?
SELECT *
FROM orders
LIMIT 10;

-- Q2: Select specific columns with clean aliases
-- Business question: Show only the columns needed for a quick sales view.
SELECT OrderID,
       Date        AS order_date,
       Product,
       Quantity    AS qty,
       TotalPrice  AS order_value
FROM orders
LIMIT 10;

-- Q3: Unique values
-- Business question: Which products do we sell?
SELECT DISTINCT Product
FROM orders
ORDER BY Product;


-- ############################################################
-- SECTION B: FILTERING WITH WHERE
-- ############################################################

-- Q4: Equality + comparison
-- Business question: Which delivered orders were worth more than 2,500?
SELECT OrderID, Date, Product, Quantity, TotalPrice
FROM orders
WHERE OrderStatus = 'Delivered'
  AND TotalPrice > 2500
ORDER BY TotalPrice DESC;

-- Q5: Date range with BETWEEN
-- Business question: How many orders were placed in calendar year 2024?
SELECT COUNT(*) AS orders_in_2024
FROM orders
WHERE Date BETWEEN '2024-01-01' AND '2024-12-31';

-- Q6: IN + AND
-- Business question: Credit-card orders for Laptops and Phones.
SELECT OrderID, Product, Quantity, PaymentMethod, TotalPrice
FROM orders
WHERE Product IN ('Laptop', 'Phone')
  AND PaymentMethod = 'Credit Card'
ORDER BY TotalPrice DESC
LIMIT 15;

-- Q7: Pattern matching with LIKE
-- Business question: Orders shipped to addresses on a street number starting with 9.
SELECT OrderID, ShippingAddress, Product, TotalPrice
FROM orders
WHERE ShippingAddress LIKE '9%'
ORDER BY ShippingAddress
LIMIT 15;

-- Q8: NULL handling
-- Business question: How many orders used NO coupon?
SELECT COUNT(*) AS orders_without_coupon
FROM orders
WHERE CouponCode IS NULL;


-- ############################################################
-- SECTION C: SORTING WITH ORDER BY
-- ############################################################

-- Q9: Top 10 highest value orders
-- Business question: Which 10 orders brought in the most revenue?
SELECT OrderID, Date, CustomerID, Product, Quantity, UnitPrice, TotalPrice, OrderStatus
FROM orders
ORDER BY TotalPrice DESC
LIMIT 10;

-- Q10: Multi-column sort
-- Business question: Latest orders first; within the same date, biggest order first.
SELECT OrderID, Date, Product, TotalPrice
FROM orders
ORDER BY Date DESC, TotalPrice DESC
LIMIT 10;


-- ############################################################
-- SECTION D: AGGREGATIONS (COUNT, SUM, AVG)
-- ############################################################

-- Q11: Overall business KPIs
-- Business question: What is the overall size of the business?
SELECT COUNT(*)                     AS total_orders,
       COUNT(DISTINCT CustomerID)   AS unique_customers,
       SUM(Quantity)                AS units_sold,
       ROUND(SUM(TotalPrice), 2)    AS total_revenue,
       ROUND(AVG(TotalPrice), 2)    AS avg_order_value,
       MIN(TotalPrice)              AS smallest_order,
       MAX(TotalPrice)              AS largest_order
FROM orders;

-- Q12: COUNT(*) vs COUNT(column), the NULL rule
-- Business question: How many rows exist vs how many actually have a coupon?
SELECT COUNT(*)           AS all_rows,
       COUNT(CouponCode)  AS rows_with_coupon,
       COUNT(*) - COUNT(CouponCode) AS rows_with_null_coupon
FROM orders;


-- ############################################################
-- SECTION E: GROUP BY
-- ############################################################

-- Q13: Revenue by product
-- Business question: Which products earn the most?
SELECT Product,
       COUNT(*)                  AS orders,
       SUM(Quantity)             AS units_sold,
       ROUND(SUM(TotalPrice), 2) AS revenue,
       ROUND(AVG(TotalPrice), 2) AS avg_order_value
FROM orders
GROUP BY Product
ORDER BY revenue DESC;

-- Q14: Orders by status
-- Business question: How healthy is the order pipeline?
SELECT OrderStatus,
       COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM orders), 2) AS pct_of_orders
FROM orders
GROUP BY OrderStatus
ORDER BY orders DESC;

-- Q15: Revenue by payment method
-- Business question: How do customers prefer to pay, and what do they spend?
SELECT PaymentMethod,
       COUNT(*)                  AS orders,
       ROUND(SUM(TotalPrice), 2) AS revenue,
       ROUND(AVG(TotalPrice), 2) AS avg_order_value
FROM orders
GROUP BY PaymentMethod
ORDER BY revenue DESC;

-- Q16: Marketing channel performance
-- Business question: Which referral source drives the most revenue?
SELECT ReferralSource,
       COUNT(*)                  AS orders,
       ROUND(SUM(TotalPrice), 2) AS revenue,
       ROUND(AVG(TotalPrice), 2) AS avg_order_value
FROM orders
GROUP BY ReferralSource
ORDER BY revenue DESC;

-- Q17: Coupon effectiveness (NULL replaced with a label)
-- Business question: Do coupon orders differ from non-coupon orders?
SELECT COALESCE(CouponCode, 'No Coupon') AS coupon,
       COUNT(*)                          AS orders,
       ROUND(SUM(TotalPrice), 2)         AS revenue,
       ROUND(AVG(TotalPrice), 2)         AS avg_order_value
FROM orders
GROUP BY COALESCE(CouponCode, 'No Coupon')
ORDER BY orders DESC;

-- Q18: Yearly revenue
-- Business question: Is revenue growing year over year? (2025 covers Jan-Jun only)
SELECT STRFTIME('%Y', Date)      AS year,
       COUNT(*)                  AS orders,
       ROUND(SUM(TotalPrice), 2) AS revenue,
       ROUND(AVG(TotalPrice), 2) AS avg_order_value
FROM orders
GROUP BY STRFTIME('%Y', Date)
ORDER BY year;

-- Q19: Monthly revenue trend
-- Business question: Which months were the strongest?
SELECT STRFTIME('%Y-%m', Date)   AS month,
       COUNT(*)                  AS orders,
       ROUND(SUM(TotalPrice), 2) AS revenue
FROM orders
GROUP BY STRFTIME('%Y-%m', Date)
ORDER BY revenue DESC
LIMIT 10;


-- ############################################################
-- SECTION F: HAVING (filter AFTER grouping)
-- ############################################################

-- Q20: HAVING on an aggregate
-- Business question: Which products have an average order value above 1,050?
SELECT Product,
       COUNT(*)                  AS orders,
       ROUND(AVG(TotalPrice), 2) AS avg_order_value
FROM orders
GROUP BY Product
HAVING AVG(TotalPrice) > 1050
ORDER BY avg_order_value DESC;

-- Q21: WHERE + GROUP BY + HAVING together
-- Business question: Among DELIVERED orders only, which product + referral
--                    combinations earned more than 9,000 in revenue?
SELECT Product,
       ReferralSource,
       COUNT(*)                  AS orders,
       ROUND(SUM(TotalPrice), 2) AS revenue
FROM orders
WHERE OrderStatus = 'Delivered'
GROUP BY Product, ReferralSource
HAVING SUM(TotalPrice) > 9000
ORDER BY revenue DESC;

-- Q22: Repeat customers
-- Business question: Which customers placed more than one order?
SELECT CustomerID,
       COUNT(*)                  AS orders,
       ROUND(SUM(TotalPrice), 2) AS total_spent
FROM orders
GROUP BY CustomerID
HAVING COUNT(*) > 1
ORDER BY total_spent DESC;


-- ############################################################
-- SECTION G: BONUS (percentage contribution, conditional aggregation)
-- ############################################################

-- Q23: Percentage contribution of each product to total revenue
-- Business question: What share of total revenue does each product bring?
SELECT Product,
       ROUND(SUM(TotalPrice), 2) AS revenue,
       ROUND(100.0 * SUM(TotalPrice) / (SELECT SUM(TotalPrice) FROM orders), 2) AS pct_of_revenue
FROM orders
GROUP BY Product
ORDER BY revenue DESC;

-- Q24: Cancellation + return rate per product (CASE inside SUM)
-- Business question: Which products lose the most orders to cancellation/returns?
SELECT Product,
       COUNT(*) AS orders,
       SUM(CASE WHEN OrderStatus IN ('Cancelled', 'Returned') THEN 1 ELSE 0 END) AS lost_orders,
       ROUND(100.0 * SUM(CASE WHEN OrderStatus IN ('Cancelled', 'Returned') THEN 1 ELSE 0 END)
             / COUNT(*), 2) AS lost_order_pct
FROM orders
GROUP BY Product
ORDER BY lost_order_pct DESC;

-- Q25: Revenue actually realised vs revenue at risk
-- Business question: How much money is from Delivered/Shipped orders vs
--                    Cancelled/Returned/Pending?
SELECT CASE
         WHEN OrderStatus IN ('Delivered', 'Shipped')  THEN 'Realised (Delivered/Shipped)'
         WHEN OrderStatus IN ('Cancelled', 'Returned') THEN 'Lost (Cancelled/Returned)'
         ELSE 'In progress (Pending)'
       END AS revenue_bucket,
       COUNT(*)                  AS orders,
       ROUND(SUM(TotalPrice), 2) AS revenue
FROM orders
GROUP BY revenue_bucket
ORDER BY revenue DESC;
