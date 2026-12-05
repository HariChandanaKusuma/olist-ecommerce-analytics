-- Task 1: canceled or unavailable orders in 2017, 10 newest
SELECT order_id, 
    order_status, 
    order_purchase_timestamp as purchased_at
FROM orders
WHERE (order_status = 'canceled' or order_status = 'unavailable')
    and (order_purchase_timestamp >= '2017-01-01' and order_purchase_timestamp < '2018-01-01')
ORDER BY purchased_at desc
LIMIT 10;

-- Task 2: distinct order statuses
SELECT DISTINCT order_status
FROM orders;

-- Task 3: all furniture categories (name contains 'moveis')
SELECT DISTINCT product_category_name
FROM products
WHERE product_category_name LIKE '%moveis%';

-- Task 4: orders still in progress (not delivered, canceled or unavailable), 10 newest
SELECT order_id, 
    order_status, 
    order_purchase_timestamp as purchased_at
FROM orders
WHERE order_status NOT IN ('delivered','canceled','unavailable')
ORDER BY purchased_at desc
LIMIT 10;

-- Task 5: orders in Nov 2017 — BETWEEN vs half-open range
SELECT COUNT(order_purchase_timestamp) 
FROM orders
WHERE order_purchase_timestamp BETWEEN '2017-11-1' AND '2017-12-1';

SELECT COUNT(order_purchase_timestamp) 
FROM orders
WHERE order_purchase_timestamp >= '2017-11-1' 
AND order_purchase_timestamp < '2017-12-1';

-- Task 6: payment types used when an order is paid in 2+ parts
/*Goal: list the different payment types used in payments where
 payment_sequential is 2 or more. (Peek at the table first if you 
 need the column names.)*/
SELECT DISTINCT payment_type
FROM order_payments
WHERE payment_sequential >=2;
