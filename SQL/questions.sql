-- ===================================================================
-- E-COMMERCE BUSINESS ANALYSIS QUESTIONS
-- Complete this file by writing SQL queries and answers below each question
-- ===================================================================

-- ===================================================================
-- 🎯 CUSTOMER ANALYTICS
-- ===================================================================

-- Question 1: Who are your most valuable customers? (Top 20 by total spending)
-- SQL Query:
SELECT O.CUSTOMER_ID ,
SUM(OI.PRICE) AS TOTAL 
FROM ORDERS_DATASET O
JOIN ORDER_ITEMS_DATASET OI ON O.ORDER_ID = OI.ORDER_ID
GROUP BY O.CUSTOMER_ID
ORDER BY SUM(OI.PRICE) desc LIMIT 20;

-- Answer/Insights:
-- 1617b1357756262bfa56ab541c47bc16 is the most values customer with total purchase 13440

-- Question 2: Which states/cities generate the most revenue?
-- SQL Query:
select s.seller_city  , 
round(sum(oi.price) ,2) as total_Revenue
from sellers_dataset s 
left join order_items_dataset oi on oi.seller_id = s.seller_id
group by s.seller_city 
order by total_Revenue desc limit 10;

-- Answer/Insights:
-- sao paulo have to most revenue 235027.41

-- Question 3: What's the average customer lifetime value?
-- SQL Query:

SELECT O.CUSTOMER_ID ,
count(oi.order_id) ,
avg(OI.PRICE) AS TOTAL 
FROM ORDERS_DATASET O
JOIN ORDER_ITEMS_DATASET OI ON O.ORDER_ID = OI.ORDER_ID
GROUP BY O.CUSTOMER_ID
ORDER BY total desc LIMIT 20;

-- Step 1: Total spend per customer
WITH customer_totals AS (
    SELECT 
        o.customer_id,
        SUM(oi.price) AS total_spend
    FROM orders_dataset o
    JOIN order_items_dataset oi 
        ON o.order_id = oi.order_id
    GROUP BY o.customer_id
)
-- Step 2: Average across all customers
SELECT 
    AVG(total_spend) AS avg_customer_lifetime_value
FROM customer_totals;

-- Answer/Insights:
-- avg_customer_lifetime_value = 146.864784371126

-- Question 4: How many customers make repeat purchases vs one-time buyers?
-- SQL Query:
WITH CUSTOMER_COUNT AS(
SELECT O.CUSTOMER_ID ,
COUNT(DISTINCT(O.ORDER_ID)) AS TOTAL_ORDERS
FROM orders_dataset O
GROUP BY O.CUSTOMER_ID
) 
SELECT 
SUM(CASE WHEN TOTAL_ORDERS = 1 THEN 1 ELSE 0 END) AS ONE_TIME_BUYERS,
SUM(CASE WHEN TOTAL_ORDERS > 1 THEN 1 ELSE 0 END ) AS repeat_TIME_BUYERS
FROM CUSTOMER_COUNT;
 

-- Answer/Insights:
# ONE_TIME_BUYERS = 98059
# repeat_TIME_BUYERS = 0

-- Question 5: What's the customer acquisition trend over time?
-- SQL Query:
with first_purchase as (
select customer_id , 
min(order_purchase_date) as first_purchase_date
from orders_dataset 
group by customer_id
)
select date_format(first_purchase_date , "%Y, %m") as month,
count(customer_id) as new_customers
from first_purchase 
group by month 
order by month;


-- ===================================================================
-- 📦 PRODUCT & CATEGORY ANALYTICS
-- ===================================================================

-- Question 6: Which product categories drive the most revenue?
-- SQL Query:
SELECT P.product_category_name,
ROUND(SUM(OI.PRICE) , 2) AS REVENUE
FROM products_dataset P
LEFT JOIN order_items_dataset OI ON OI.product_id = P.product_id
GROUP BY P.product_category_name
ORDER BY  REVENUE DESC LIMIT 10;

-- Answer/Insights:
-- relogios_presentes HAS THE MOST REVENUE OF 302521.49

-- Question 7: What are the top 15 best-selling individual products?
-- SQL Query:
-- PRODUCT BY MOST QUANTITY
SELECT product_id ,
COUNT(order_id) AS TOTAL_QUANTITY
FROM order_items_dataset 
GROUP BY product_id
ORDER BY TOTAL_QUANTITY DESC;

SELECT product_id ,
ROUND(SUM(PRICE) , 2) AS TOTAL_SALES
FROM order_items_dataset 
GROUP BY product_id
ORDER BY TOTAL_SALES DESC;


-- Answer/Insights:
-- 6cdd53843498f92890544667809f1595 HAS THE MOST NUMBER OF SALES = 154
-- 6cdd53843498f92890544667809f1595 ASLO HAVE THE MOST POFIT = 54002.2

-- Question 8: How do product categories perform over time (monthly trends)?
-- SQL Query:
SELECT DATE_FORMAT(O.order_purchase_date, "%Y - %M") AS MONTH ,
P.product_category_name ,
ROUND(SUM(OI.price ) ,2) AS TOTAL_REVENUE,
COUNT(OI.order_item_id) AS TOTAL_ITEMS_SOLD 
FROM orders_dataset o
JOIN order_items_dataset OI ON OI.order_id = O.order_id 
JOIN products_dataset P ON OI.product_id = P.product_id
GROUP BY MONTH ,P.product_category_name
ORDER BY MONTH , TOTAL_REVENUE DESC;



-- Question 9: What's the typical basket size 
-- SQL Query:
-- basket size
with order_totals as (
select order_id , 
count(order_item_id) as total_items , 
sum(price) as total_profit 
from order_items_dataset 
group by order_id )
select 
avg(total_items) as avg_items_per_order , 
avg(total_profit) as avg_order_value
from order_totals; --  1.1027, 146.864784371126 


-- ===================================================================
-- 🏪 SELLER ANALYTICS
-- ===================================================================

-- Question 10: Who are your top performing sellers by revenue?
-- SQL Query:
select s.seller_id , 
sum(oi.order_item_id) as total_revenue 
from sellers_dataset s 
left join order_items_dataset oi on oi.seller_id = s.seller_id 
group by s.seller_id 
order by total_revenue desc limit 10;

-- Answer/Insights:
 -- 9f505651f4a6abe901a56cdc21508025 has the most revenue of 459

-- Question 11: What's the geographic distribution of successful sellers?
-- SQL Query:
SELECT 
    s.seller_state,
    s.seller_city,
    s.seller_id,
    SUM(oi.price) AS total_revenue,
    COUNT(oi.order_id) AS total_orders
FROM sellers_dataset s
LEFT JOIN order_items_dataset oi 
       ON oi.seller_id = s.seller_id
GROUP BY s.seller_state, s.seller_city, s.seller_id
ORDER BY total_revenue DESC
LIMIT 10;

-- state-wise performance
SELECT 
    s.seller_state,
    SUM(oi.price) AS total_revenue,
    COUNT(DISTINCT s.seller_id) AS total_sellers,
    COUNT(oi.order_id) AS total_orders
FROM sellers_dataset s
LEFT JOIN order_items_dataset oi 
       ON oi.seller_id = s.seller_id
GROUP BY s.seller_state
ORDER BY total_revenue DESC;

-- Answer/Insights:


-- Question 12: Which sellers excel in which product categories?
-- SQL Query:
SELECT 
    p.product_category_name,
    s.seller_id,
    SUM(oi.price) AS total_revenue,
    COUNT(oi.order_id) AS total_orders
FROM order_items_dataset oi
JOIN products_dataset p 
      ON oi.product_id = p.product_id
JOIN sellers_dataset s 
      ON oi.seller_id = s.seller_id
GROUP BY p.product_category_name, s.seller_id
ORDER BY p.product_category_name, total_revenue DESC;

-- Answer/Insights:


-- Question 14: How do seller performance metrics compare?
-- SQL Query:
-- Question 14: How do seller performance metrics compare?
SELECT 
    s.seller_id,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    SUM(oi.price) AS total_revenue,
    SUM(oi.order_item_id) AS total_items_sold,
    ROUND(SUM(oi.price) / COUNT(DISTINCT oi.order_id), 2) AS avg_order_value,
    ROUND(AVG(oi.price), 2) AS avg_item_price
FROM sellers_dataset s
LEFT JOIN order_items_dataset oi 
       ON s.seller_id = oi.seller_id
GROUP BY s.seller_id
ORDER BY total_revenue DESC;



