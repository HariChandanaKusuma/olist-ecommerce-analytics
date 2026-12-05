-- Task 13: Price bands for every item sold (CASE WHEN)
-- Table: order_items
-- Steps:
--   1. Make a column price_band:
--        under 100 = 'budget', under 500 = 'standard', everything else = 'premium'
--   2. Count the items in each band
--   3. Show 2 columns: price_band, and the count of rows named items
--   4. Sort by items, biggest first
-- Check: the bands must add up to 112,650 rows
SELECT
    CASE
        WHEN price<100 THEN 'budget'
        WHEN price<500 THEN 'standard'
        ELSE 'premium'
    end as price_band,
    count(order_item_id) as items
FROM order_items
GROUP BY price_band
ORDER BY items desc;




-- Task 14: Products per category, with blanks labelled (COALESCE)
-- Table: products
-- Steps:
--   1. Make a column category: product_category_name, but NULL becomes 'unknown'
--   2. Count the products in each category, name it products
--   3. Keep only categories with at least 600 products (HAVING rep)
--   4. Show 2 columns: category, products
--   5. Sort by products, biggest first
-- Check: there should be an 'unknown' row with 610 products
SELECT coalesce(product_category_name,'unknown') as category,
        count(*) as products
FROM products
GROUP BY category 
HAVING count(*)>=600
order by products desc;




-- Task 15: Share of orders that were delivered (CASE WHEN + CAST)
-- Table: orders
-- Steps:
--   1. share_wrong: count delivered orders with SUM(CASE WHEN ... THEN 1 ELSE 0 END),
--      divided by COUNT(*). No CAST.
--   2. share_right: the same calculation, but CAST the SUM to NUMERIC first,
--      and ROUND to 4 decimal places
--   3. Show 2 columns: share_wrong, share_right (1 row)
-- Note: you can't reuse an alias inside the same SELECT. Copy-paste the SUM(CASE ...) part.
-- Check: share_wrong = 0, share_right = 96,478 / 99,441
SELECT sum(case when order_status='delivered' then 1 else 0 end)/count(*) as share_wrong,
    round(cast(SUM(CASE WHEN order_status='delivered' THEN 1 else 0 end) as numeric)/count(*),4) as share_right
from orders;




-- Task 16: Orders per year (EXTRACT)
-- Table: orders
-- Steps:
--   1. Make a column order_year: the year of order_purchase_timestamp
--   2. Count the orders in each year, name it orders
--   3. Show 2 columns: order_year, orders · Sort by order_year, oldest first
-- Check: the years must add up to 99,441 orders
SELECT extract(year from order_purchase_timestamp) as order_year,
    count(*) as orders
FROM orders
GROUP BY order_year
ORDER BY order_year;




-- Task 17 (Q1): GMV and orders per month, Jan 2017 to Aug 2018
-- Tables: orders, order_items (INNER JOIN on order_id)
-- Steps:
--   1. Make a column month: DATE_TRUNC to month of o.order_purchase_timestamp,
--      CAST AS DATE so it shows no time
--   2. gmv = SUM of oi.price, ROUND to 2
--   3. orders = number of DISTINCT order_ids
--   4. WHERE: exclude 'canceled' and 'unavailable'
--      AND purchase date from 2017-01-01 up to (not including) 2018-09-01
--   5. Group by month · Sort by month, oldest first
--   6. Show 3 columns: month, gmv, orders
-- Check: exactly 20 rows (2017-01 to 2018-08)
SELECT cast(DATE_TRUNC('month',o.order_purchase_timestamp) as date) as month_clean,
    ROUND(SUM(oi.price),2) AS gmv,
    count(DISTINCT o.order_id) AS num_orders
FROM orders as o 
INNER JOIN order_items as oi 
    ON o.order_id=oi.order_id
WHERE o.order_status<>'canceled' and o.order_status<>'unavailable'
    and o.order_purchase_timestamp>='2017-01-01'
    and o.order_purchase_timestamp <'2018-09-01' 
GROUP BY month_clean
ORDER BY month_clean;
