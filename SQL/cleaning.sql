-- ALL THE TABLES IN OUR DATASET
SHOW TABLES; 



-- ===================================================================
-- COMPREHENSIVE DATA ANALYSIS FOR OLIST E-COMMERCE DATASET
-- ===================================================================

-- ===================================================================
-- 1. ORDER_ITEMS_DATASET ANALYSIS
-- ===================================================================

-- Show table structure
DESCRIBE order_items_dataset;
SHOW CREATE TABLE order_items_dataset;

-- View sample data
SELECT * FROM order_items_dataset LIMIT 10;

-- Basic counts and uniqueness
SELECT COUNT(*) as total_records FROM order_items_dataset;

SELECT COUNT(DISTINCT order_id) as unique_orders FROM order_items_dataset;
SELECT COUNT(DISTINCT order_item_id) as unique_order_items FROM order_items_dataset;
SELECT COUNT(DISTINCT product_id) as unique_products FROM order_items_dataset;
SELECT COUNT(DISTINCT seller_id) as unique_sellers FROM order_items_dataset;

-- Check for nulls in key columns
SELECT 
    SUM(CASE WHEN order_id IS NULL OR order_id = '' THEN 1 ELSE 0 END) as missing_order_id,
    SUM(CASE WHEN order_item_id IS NULL OR order_item_id = '' THEN 1 ELSE 0 END) as missing_order_item_id,
    SUM(CASE WHEN product_id IS NULL OR product_id = '' THEN 1 ELSE 0 END) as missing_product_id,
    SUM(CASE WHEN seller_id IS NULL OR seller_id = '' THEN 1 ELSE 0 END) as missing_seller_id,
    SUM(CASE WHEN shipping_deadline IS NULL THEN 1 ELSE 0 END) as missing_shipping_limit,
    SUM(CASE WHEN price IS NULL OR price = '' THEN 1 ELSE 0 END) as missing_price,
    SUM(CASE WHEN freight_value IS NULL OR freight_value = '' THEN 1 ELSE 0 END) as missing_freight_value 
FROM order_items_dataset;

--  Deleting the rows where value is null
Select count(*) from order_items_dataset
where freight_value is null or freight_value = '' or  price < 1 or freight_value < 1
limit 10; -- 526
-- so we need to delete these 526 rows
SET SQL_SAFE_UPDATES = 0;

Delete from order_items_dataset 
where freight_value is null or freight_value = '' or  price < 1 or freight_value < 1;

select count(*) from order_items_dataset; -- 112124 

-- Changing the shipping_limit_date to shipping_deadline and datatype to datetime
Alter table order_items_dataset
change shipping_limit_date shipping_deadline date;
Describe order_items_dataset;

select * from order_items_dataset limit 10;

-- Price and freight analysis
SELECT 
    MIN(price) as min_price,
    MAX(price) as max_price,
    AVG(price) as avg_price,
    MIN(freight_value) as min_freight,
    MAX(freight_value) as max_freight,
    AVG(freight_value) as avg_freight
FROM order_items_dataset;

-- Items per order distribution
SELECT 
    order_id,
    COUNT(*) as items_per_order
FROM order_items_dataset
GROUP BY order_id
ORDER BY items_per_order DESC
LIMIT 10;

-- Primary key check
SELECT COUNT(DISTINCT order_id, order_item_id) as unique_combinations FROM order_items_dataset;

alter table order_items_dataset
modify order_id varchar(50);

alter table order_items_dataset 
add primary key(order_id  , order_item_id);

/*
OBSERVATIONS FOR ORDER_ITEMS_DATASET:
- PRIMARY KEY: (order_id, order_item_id)
- Contains item-level details for each order
- Price and freight_value are monetary fields
- Multiple items can belong to same order
- Links orders to products and sellers
*/

-- ===================================================================
-- 2. ORDER_PAYMENTS_DATASET ANALYSIS
-- ===================================================================

-- Show table structure
DESCRIBE order_payments_dataset;
SHOW CREATE TABLE order_payments_dataset;

-- View sample data
SELECT * FROM order_payments_dataset LIMIT 10;

-- Basic counts
SELECT COUNT(*) as total_payment_records FROM order_payments_dataset; -- 103875
SELECT COUNT(DISTINCT order_id) as unique_orders_with_payments FROM order_payments_dataset; -- 99440

-- Payment type analysis
SELECT 
    payment_type,
    COUNT(*) as frequency,
    AVG(payment_value) as avg_payment_value,
    SUM(payment_value) as total_payment_value
FROM order_payments_dataset
GROUP BY payment_type
ORDER BY frequency DESC;

-- Payment installments analysis
SELECT 
    payment_installments,
    COUNT(*) as frequency,
    AVG(payment_value) as avg_payment_value
FROM order_payments_dataset
GROUP BY payment_installments
ORDER BY payment_installments;

-- Check for nulls
SELECT 
    SUM(CASE WHEN order_id IS NULL OR order_id = '' THEN 1 ELSE 0 END) as missing_order_id,
    SUM(CASE WHEN payment_sequential IS NULL OR payment_sequential = '' THEN 1 ELSE 0 END) as missing_payment_sequential,
    SUM(CASE WHEN payment_type IS NULL OR payment_type = '' or payment_type = 'not_defined' THEN 1 ELSE 0 END ) as missing_payment_type,
    SUM(CASE WHEN payment_installments IS NULL OR payment_installments = '' or payment_installments = 0 THEN 1 ELSE 0 END) as missing_payment_installments,
    SUM(CASE WHEN payment_value IS NULL or payment_value = 0 THEN 1 ELSE 0 END) as missing_payment_value
FROM order_payments_dataset;

/* missing payment type = 3
missing_payment_installments = 2
missing_payment_value = 9

we need to delete these rows
*/

delete from order_payments_dataset 
where payment_type IS NULL OR payment_type = '' or payment_type = 'not_defined'; -- 3 rows affected

delete from order_payments_dataset
where payment_installments IS NULL OR payment_installments = '' or payment_installments = 0; -- 2 rows affected

delete from order_payments_dataset
where payment_value IS NULL or payment_value = 0; -- 6 rows affected
 
-- Payment value statistics
SELECT 
    MIN(payment_value) as min_payment, -- 0.01
    MAX(payment_value) as max_payment, -- 13664.08
    AVG(payment_value) as avg_payment, -- 154.1148831768834
    COUNT(DISTINCT payment_value) as unique_payment_values -- 29075
FROM order_payments_dataset;

-- Orders with multiple payments
SELECT 
    order_id,
    COUNT(*) as payment_count,
    round(SUM(payment_value)  , 2) as total_order_value
FROM order_payments_dataset
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY payment_count DESC
LIMIT 10;

-- Primary key check
SELECT COUNT(DISTINCT order_id, payment_sequential) as unique_combinations FROM order_payments_dataset; -- 103875

alter table order_payments_dataset
modify order_id varchar(50);

alter table order_payments_dataset
add primary key(order_id , payment_sequential);

/*
OBSERVATIONS FOR ORDER_PAYMENTS_DATASET:
- PRIMARY KEY: (order_id, payment_sequential)
- Multiple payment methods possible per order
- Common payment types: credit_card, boleto, voucher, debit_card
- Payment installments vary from 1 to 24+
- Some orders split across multiple payment methods
*/

-- ===================================================================
-- 3. ORDERS_DATASET ANALYSIS
-- ===================================================================

-- Show table structure
DESCRIBE orders_dataset;
SHOW CREATE TABLE orders_dataset;



-- View sample data
SELECT * FROM orders_dataset LIMIT 10;

-- need to change date columns to date from text 
UPDATE orders_dataset 
SET 
    order_purchase_timestamp = NULLIF(order_purchase_timestamp, ''),
    order_approved_at = NULLIF(order_approved_at, ''),
    order_delivered_carrier_date = NULLIF(order_delivered_carrier_date, ''),
    order_delivered_customer_date = NULLIF(order_delivered_customer_date, ''),
    order_estimated_delivery_date = NULLIF(order_estimated_delivery_date, '');
    
-- Allow NULL values in the conversion
ALTER TABLE orders_dataset
CHANGE order_purchase_timestamp order_purchase_date DATETIME NULL,
MODIFY order_approved_at DATETIME NULL, 
MODIFY order_delivered_carrier_date DATETIME NULL,
MODIFY order_delivered_customer_date DATETIME NULL,
MODIFY order_estimated_delivery_date DATETIME NULL;
    
-- Basic counts
SELECT COUNT(*) as total_orders FROM orders_dataset; -- 99441
SELECT COUNT(DISTINCT order_id) as unique_orders FROM orders_dataset; -- 99441
SELECT COUNT(DISTINCT customer_id) as unique_customers FROM orders_dataset; -- 99441

-- Order status analysis
SELECT 
    order_status,
    COUNT(*) as frequency,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders_dataset), 4) as percentage
FROM orders_dataset
GROUP BY order_status
ORDER BY frequency DESC;

-- Check for nulls in date columns
SELECT 
    SUM(CASE WHEN order_id = '' OR order_id IS NULL THEN 1 ELSE 0 END) AS empty_order_id,
    SUM(CASE WHEN customer_id = '' OR customer_id IS NULL THEN 1 ELSE 0 END) AS empty_customer_id,
    SUM(CASE WHEN order_status = '' OR order_status IS NULL THEN 1 ELSE 0 END) AS empty_order_status,
    SUM(CASE WHEN   order_purchase_date IS NULL THEN 1 ELSE 0 END) AS empty_purchase_timestamp,
    SUM(CASE WHEN  order_approved_at IS NULL THEN 1 ELSE 0 END) AS empty_approved_at,
    SUM(CASE WHEN  order_delivered_carrier_date IS NULL THEN 1 ELSE 0 END) AS empty_delivered_carrier,
    SUM(CASE WHEN  order_delivered_customer_date IS NULL THEN 1 ELSE 0 END) AS empty_delivered_customer,
    SUM(CASE WHEN  order_estimated_delivery_date IS NULL THEN 1 ELSE 0 END) AS empty_estimated_delivery
FROM orders_dataset;

 /* we should remove those rows where 
order_approved_at < order_purchase_date
order_delivered_carrier_date < order_approved_at
order_delivered_customer_date < order_delivered_carrier_date

cause these are invalid values
*/
select count(*) from orders_dataset
where order_approved_at < order_purchase_date or order_delivered_carrier_date < order_approved_at or order_delivered_customer_date < order_delivered_carrier_date;
 -- 1382
 
 
delete from orders_dataset
where order_approved_at < order_purchase_date or 
order_delivered_carrier_date < order_approved_at or 
order_delivered_customer_date < order_delivered_carrier_date
; -- 1382 rows affected

-- Date range analysis
SELECT 
    MIN(order_purchase_date) as earliest_order,
    MAX(order_purchase_date) as latest_order,
    MIN(order_delivered_customer_date) as earliest_delivery,
    MAX(order_delivered_customer_date) as latest_delivery
FROM orders_dataset;



-- Orders per customer
SELECT 
    customer_id,
    COUNT(*) as orders_per_customer
FROM orders_dataset
GROUP BY customer_id
ORDER BY orders_per_customer desc
LIMIT 10;

-- Average delivery time (for delivered orders)
SELECT 
    AVG(DATEDIFF(order_delivered_customer_date, order_purchase_date)) as avg_delivery_days
FROM orders_dataset
WHERE order_delivered_customer_date IS NOT NULL 
AND order_purchase_date IS NOT NULL; -- 12.5581

alter table orders_dataset
modify order_id varchar(50),
modify customer_id varchar(50);

alter table orders_dataset
add primary key(order_id);

/*
OBSERVATIONS FOR ORDERS_DATASET:
- PRIMARY KEY: order_id
- Links customers to orders
- Multiple order statuses: delivered, shipped, canceled, etc.
- Date fields track order lifecycle
- Most customers have 1 order (low repeat rate)
- Delivery time can be calculated from timestamps
*/

-- ===================================================================
-- 4. PRODUCTS_DATASET ANALYSIS
-- ===================================================================

-- Show table structure
DESCRIBE products_dataset;
SHOW CREATE TABLE products_dataset;

-- View sample data
SELECT * FROM products_dataset LIMIT 10;

-- Basic counts
SELECT COUNT(*) as total_products FROM products_dataset; -- 32340
SELECT COUNT(DISTINCT product_id) as unique_products FROM products_dataset; -- 32340

-- Product categories
SELECT 
    product_category_name,
    COUNT(*) as product_count
FROM products_dataset
WHERE product_category_name IS NOT NULL
GROUP BY product_category_name
ORDER BY product_count DESC
LIMIT 15;

-- Check for nulls
SELECT 
    SUM(CASE WHEN product_id IS NULL OR product_id = '' THEN 1 ELSE 0 END) as missing_product_id,
    SUM(CASE WHEN product_category_name IS NULL OR product_category_name = '' THEN 1 ELSE 0 END) as missing_category,
    SUM(CASE WHEN product_name_lenght IS NULL OR product_name_lenght = '' or  product_name_lenght = 0 THEN 1 ELSE 0 END) as missing_name_length,
    SUM(CASE WHEN product_description_lenght IS NULL OR product_description_lenght = '' OR product_description_lenght = 0 THEN 1 ELSE 0 END) as missing_desc_length,
    SUM(CASE WHEN product_photos_qty IS NULL OR product_photos_qty = '' THEN 1 ELSE 0 END) as missing_photos_qty,
    SUM(CASE WHEN product_weight_g IS NULL OR product_weight_g = '' or  product_weight_g = 0 THEN 1 ELSE 0 END) as missing_weight,
    SUM(CASE WHEN product_length_cm IS NULL OR product_length_cm = '' OR product_length_cm = 0 THEN 1 ELSE 0 END) as missing_length,
    SUM(CASE WHEN product_height_cm IS NULL OR product_height_cm = ''  OR product_height_cm = 0 THEN 1 ELSE 0 END) as missing_height,
    SUM(CASE WHEN product_width_cm IS NULL OR product_width_cm = '' OR product_width_cm = 0 THEN 1 ELSE 0 END) as missing_width
FROM products_dataset;

-- missing weight so i think these are null values
select * from products_dataset 
where product_weight_g IS NULL OR product_weight_g = '' or  product_weight_g = 0;

delete from products_dataset
where product_weight_g IS NULL OR product_weight_g = '' or  product_weight_g = 0;

-- Product dimensions and weight analysis
SELECT 
    MIN(product_name_lenght) as min_name_length,
    MAX(product_name_lenght) as max_name_length,
    AVG(product_name_lenght) as avg_name_length,
    MIN(product_description_lenght) as min_desc_length,
    MAX(product_description_lenght) as max_desc_length,
    AVG(product_description_lenght) as avg_desc_length
FROM products_dataset;

SELECT 
    MIN(product_weight_g) as min_weight,
    MAX(product_weight_g) as max_weight,
    AVG(product_weight_g) as avg_weight,
    MIN(product_photos_qty) as min_photos,
    MAX(product_photos_qty) as max_photos,
    AVG(product_photos_qty) as avg_photos
FROM products_dataset;

-- Physical dimensions analysis
SELECT 
    MIN(product_length_cm) as min_length,
    MAX(product_length_cm) as max_length,
    AVG(product_length_cm) as avg_length,
    MIN(product_height_cm) as min_height,
    MAX(product_height_cm) as max_height,
    AVG(product_height_cm) as avg_height,
    MIN(product_width_cm) as min_width,
    MAX(product_width_cm) as max_width,
    AVG(product_width_cm) as avg_width
FROM products_dataset;

describe products_dataset;

alter table products_dataset
modify product_id varchar(50) primary key;

/*
OBSERVATIONS FOR PRODUCTS_DATASET:
- PRIMARY KEY: product_id
- Contains product catalog information
- Many product categories available
- Product descriptions vary in length
- Physical dimensions help with shipping calculations
- Photo quantity varies per product

*/

-- ===================================================================
-- 5. SELLERS_DATASET ANALYSIS
-- ===================================================================

-- Show table structure
DESCRIBE sellers_dataset;
SHOW CREATE TABLE sellers_dataset;

-- View sample data
SELECT * FROM sellers_dataset LIMIT 10;

-- Basic counts
SELECT COUNT(*) as total_sellers FROM sellers_dataset; -- 289
SELECT COUNT(DISTINCT seller_id) as unique_sellers FROM sellers_dataset; -- 289

-- Sellers by state
SELECT 
    seller_state,
    COUNT(*) as seller_count
FROM sellers_dataset
GROUP BY seller_state
ORDER BY seller_count DESC;

-- Sellers by city (top 15)
SELECT 
    seller_city,
    seller_state,
    COUNT(*) as seller_count
FROM sellers_dataset
GROUP BY seller_city, seller_state
ORDER BY seller_count DESC
LIMIT 15;

-- Check for nulls
SELECT 
    SUM(CASE WHEN seller_id IS NULL OR seller_id = '' THEN 1 ELSE 0 END) as missing_seller_id,
    SUM(CASE WHEN seller_zip_code_prefix IS NULL OR seller_zip_code_prefix = '' THEN 1 ELSE 0 END) as missing_zip_code,
    SUM(CASE WHEN seller_city IS NULL OR seller_city = '' THEN 1 ELSE 0 END) as missing_city,
    SUM(CASE WHEN seller_state IS NULL OR seller_state = 'Unknown' THEN 1 ELSE 0 END) as missing_state
FROM sellers_dataset;

delete from order_items_dataset 
where seller_id in (
select seller_id from sellers_dataset
where seller_state IS NULL OR seller_state = 'Unknown'
);



select count(*) from order_items_dataset;

delete from sellers_dataset 
where seller_state IS NULL OR seller_state = 'Unknown';

-- ZIP code prefix analysis
SELECT 
    COUNT(DISTINCT seller_zip_code_prefix) as unique_zip_prefixes
FROM sellers_dataset; -- 274

-- Unique combinations check
SELECT COUNT(DISTINCT seller_id, seller_zip_code_prefix, seller_city, seller_state) 
as unique_combinations FROM sellers_dataset;

describe sellers_dataset;
alter table sellers_dataset
modify seller_id varchar(50) primary key;
 

/*
OBSERVATIONS FOR SELLERS_DATASET:
- PRIMARY KEY: seller_id
- Geographic distribution of sellers across Brazil
- Seller location data for logistics and marketplace insights
- Most sellers concentrated in major states (SP, RJ, MG, etc.)
- ZIP prefix helps with shipping calculations
- Similar structure to customers table for geographic analysis
*/

-- ===================================================================
-- 6. CUSTOMERS TABLE ANALYSIS
-- ===================================================================

-- Show table columns and data types
DESCRIBE customers;
-- Detailed table structure
SHOW CREATE TABLE customers;
-- View first 10 rows
SELECT * FROM customers LIMIT 10;

-- Check for null values
SELECT 
    SUM(CASE WHEN seller_id IS NULL OR seller_id = '' THEN 1 ELSE 0 END) as missing_seller_id,
    SUM(CASE WHEN seller_zip_code_prefix IS NULL OR seller_zip_code_prefix = '' THEN 1 ELSE 0 END) as missing_zip_code,
    SUM(CASE WHEN seller_city IS NULL OR seller_city = '' THEN 1 ELSE 0 END) as missing_city,
    SUM(CASE WHEN seller_state IS NULL OR seller_state = '' THEN 1 ELSE 0 END) as missing_state
FROM sellers_dataset;

-- COUNT OF ROWS
SELECT COUNT(*) FROM customers; -- 99441

-- DISTINCT COUNT OF ROWS
SELECT COUNT(DISTINCT customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, customer_state) 
FROM customers; -- 99441

-- Check uniqueness of key columns
SELECT COUNT(DISTINCT customer_id) as unique_customer_ids FROM customers;
SELECT COUNT(DISTINCT customer_unique_id) as unique_customer_unique_ids FROM customers;

-- Geographic distribution
SELECT 
    customer_state,
    COUNT(*) as customer_count
FROM customers
GROUP BY customer_state
ORDER BY customer_count DESC;

-- Top cities by customer count
SELECT 
    customer_city,
    customer_state,
    COUNT(*) as customer_count
FROM customers
GROUP BY customer_city, customer_state
ORDER BY customer_count DESC
LIMIT 15;

/*
OBSERVATIONS FOR CUSTOMERS TABLE:
- PRIMARY KEY: customer_id
- customer_unique_id is also unique
- Includes customer_city, customer_state, and ZIP prefix for geolocation purposes
- Geographic data enables regional analysis and logistics optimization
- 99,441 total customers across Brazil
*/

-- ===================================================================
-- 7 ORDER_REVIEWS_DATASET ANALYSIS
-- ===================================================================

-- Show table columns and data types
DESCRIBE order_reviews_dataset;
-- Detailed table structure
SHOW CREATE TABLE order_reviews_dataset;
-- View first 10 rows
SELECT * FROM order_reviews_dataset LIMIT 10;

-- Check for null values
SELECT COUNT(*) as null_reviews
FROM order_reviews_dataset 
WHERE REVIEW_SCORE IS NULL; -- 0

-- Review statistics
SELECT 
    COUNT(*) as total_reviews,
    COUNT(REVIEW_SCORE) as non_null_reviews,
    MAX(REVIEW_SCORE) as highest_score,
    MIN(REVIEW_SCORE) as lowest_score,
    AVG(REVIEW_SCORE) as average_score
FROM order_reviews_dataset 
WHERE REVIEW_SCORE IS NOT NULL;

-- COUNT OF ROWS
SELECT COUNT(*) FROM order_reviews_dataset; -- 99224

-- DISTINCT COUNT OF ROWS
SELECT COUNT(DISTINCT order_id) FROM order_reviews_dataset; -- 98673
SELECT COUNT(DISTINCT review_id) FROM order_reviews_dataset; -- 98410
SELECT COUNT(DISTINCT review_id, order_id) FROM order_reviews_dataset; -- 99224
SELECT COUNT(DISTINCT review_id, order_id, REVIEW_SCORE, review_creation_date, review_answer_timestamp) 
FROM order_reviews_dataset; -- 99224

-- Review score distribution
SELECT 
    REVIEW_SCORE,
    COUNT(*) as frequency,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM order_reviews_dataset), 2) as percentage
FROM order_reviews_dataset
GROUP BY REVIEW_SCORE
ORDER BY REVIEW_SCORE;

-- Check for null values in other columns
SELECT 
    SUM(CASE WHEN order_id IS NULL OR order_id = '' THEN 1 ELSE 0 END) as missing_order_id,
    SUM(CASE WHEN review_id IS NULL OR review_id = '' THEN 1 ELSE 0 END) as missing_review_id,
    SUM(CASE WHEN REVIEW_SCORE IS NULL OR REVIEW_SCORE = '' THEN 1 ELSE 0 END) as missing_review_score,
    SUM(CASE WHEN review_creation_date IS NULL OR review_creation_date = '' THEN 1 ELSE 0 END) as missing_creation_date,
    SUM(CASE WHEN review_answer_timestamp IS NULL OR review_answer_timestamp = '' THEN 1 ELSE 0 END) as missing_answer_timestamp
FROM order_reviews_dataset;

alter table order_reviews_dataset
modify order_id varchar(50) ,
modify review_id varchar(50),
add primary key(order_id , review_id);


/*
OBSERVATIONS FOR ORDER_REVIEWS_DATASET:
- PRIMARY KEY: (order_id, review_id) combined can be used for primary key
- There is a review_score for every row and it lies between 1-5 with average value of 4.0864
- 99,224 total reviews covering 98,673 unique orders
- High customer satisfaction indicated by average score above 4.0
- Review creation and answer timestamps enable response time analysis
*/


-- now we have clean data 
-- so we should connect tables with each other using primary key and foregion key

-- 1st connection order_payment - orders

select count(op.order_id) 
from order_payments_dataset op 
left join orders_dataset o on o.order_id = op.order_id
where o.order_id is null;

delete from order_payments_dataset
where order_id  not in (select order_id from orders_dataset);

alter table order_payments_dataset
add constraint fk_orders 
foreign key (order_id) references orders_dataset(order_id);

-- 2nd order_review - orders

select count(ord.order_id)
from order_reviews_dataset ord
left join orders_dataset o on o.order_id = ord.order_id
where o.order_id is null;

delete from order_reviews_dataset
where order_id not in (select order_id from orders_dataset);

alter table order_reviews_dataset
add constraint df_orders
foreign key(order_id) references orders_dataset(order_id);

-- 3rd orders_dataset -  customers through customer_id
select count(o.customer_id)
from orders_dataset o
left join customers c on c.customer_id = o.customer_id
where c.customer_id is null;



ALTER TABLE orders_dataset
ADD CONSTRAINT fk_customer
FOREIGN KEY (customer_id) REFERENCES customers(customer_id);

-- 4th  - order_items_dataset - orders_dataset

select count(oi.order_id)
from order_items_dataset oi 
left join orders_dataset o on o.order_id = oi.order_id
where o.order_id is null;

delete from order_items_dataset
where order_id not in (select order_id from orders_dataset);

alter table order_items_dataset
add constraint fk_orders_items
foreign key (order_id) references orders_dataset(order_id);

-- 5th order_items_dataset - products_dataset

select count(oi.product_id) 
from order_items_dataset oi 
left join products_dataset p on oi.product_id = p.product_id 
where p.product_id is null;

delete from order_items_dataset
where product_id not in (select product_id from products_dataset);

describe order_items_dataset;


alter table order_items_dataset
modify product_id varchar(50),
add constraint fk_prod
foreign key (product_id) references products_dataset(product_id);

-- 6th order_items_dataset - sellers

select count(*) 
from order_items_dataset oi; -- 108947

select count(oi.seller_id) 
from order_items_dataset oi
left join sellers_dataset s on s.seller_id = oi.seller_id
where s.seller_id is null;



alter table order_items_dataset
modify seller_id varchar(50) ,
add constraint fk_sellers
foreign key (seller_id) references sellers_dataset(seller_id);

-- 1. Check total order items vs valid seller matches
SELECT 
    COUNT(*) as total_order_items,
    COUNT(s.seller_id) as items_with_valid_sellers,
    COUNT(*) - COUNT(s.seller_id) as items_with_invalid_sellers
FROM order_items_dataset oi
LEFT JOIN sellers_dataset s ON oi.seller_id = s.seller_id;

-- 2. See some examples of invalid seller IDs
SELECT DISTINCT oi.seller_id as invalid_seller_id
FROM order_items_dataset oi
LEFT JOIN sellers_dataset s ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL
LIMIT 10;

-- 3. Check if these are actual missing sellers or data quality issue
SELECT 
    COUNT(DISTINCT oi.seller_id) as total_unique_sellers_in_items,
    COUNT(DISTINCT s.seller_id) as sellers_in_seller_table,
    COUNT(DISTINCT oi.seller_id) - COUNT(DISTINCT s.seller_id) as missing_sellers
FROM order_items_dataset oi
LEFT JOIN sellers_dataset s ON oi.seller_id = s.seller_id;
 
-- 4. Check which products/orders are affected 
SELECT 
    COUNT(DISTINCT oi.order_id) as orders_with_missing_sellers,
    COUNT(DISTINCT oi.product_id) as products_with_missing_sellers,
    SUM(oi.price + oi.freight_value) as revenue_from_missing_sellers
FROM order_items_dataset oi
LEFT JOIN sellers_dataset s ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;

-- Insert missing sellers with 'Unknown' location data
INSERT INTO sellers_dataset (seller_id, seller_zip_code_prefix, seller_city, seller_state)
SELECT DISTINCT 
    oi.seller_id,
    '00000' as seller_zip_code_prefix,
    'Unknown' as seller_city, 
    'Unknown' as seller_state
FROM order_items_dataset oi
LEFT JOIN sellers_dataset s ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;

-- Verify the insert worked
SELECT COUNT(*) as sellers_after_insert FROM sellers_dataset;


