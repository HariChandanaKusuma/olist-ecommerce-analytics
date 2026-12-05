-- Day 9: JOINs (INNER JOIN)
-- Task 5: First INNER JOIN: put each item's price next to its order's status
-- Tables: order_items (price) + orders (order_status), matched on order_id
-- Show: order_id, order_item_id, price, order_status. First 10 rows only
SELECT o.order_id,
    o.order_status,
    items.order_item_id,
    items.price
FROM order_items as items
INNER JOIN orders as o
    ON o.order_id=items.order_id
limit 10;


-- Task 6: GMV (Gross Merchandise Value) and number of orders
-- GMV = sum of order_items.price, excluding canceled + unavailable orders (freight not included)
-- Tables: order_items + orders (order_status), matched on order_id
-- Show: GMV (2 decimals) and number of distinct orders, in one row
SELECT ROUND(SUM(oi.price),2) total_order_value,
    count(DISTINCT o.order_id) num_of_distinct_orders
FROM orders as o 
INNER JOIN order_items as oi 
    ON o.order_id=oi.order_id
WHERE o.order_status<>'canceled' and o.order_status<>'unavailable';


-- Task 7: AOV (Average Order Value)
-- AOV = GMV / number of distinct orders (same filters as Task 6: no canceled, no unavailable)
-- Show: GMV, number of orders and AOV (2 decimals), in one row
SELECT ROUND(SUM(oi.price),2) AS gmv,
    count(DISTINCT o.order_id) AS num_orders,
    ROUND(SUM(oi.price)/count(DISTINCT o.order_id),2) AS aov
FROM orders as o 
INNER JOIN order_items as oi 
    ON o.order_id=oi.order_id
WHERE o.order_status<>'canceled' and o.order_status<>'unavailable';




-- Day 10: HAVING rep + LEFT / RIGHT / FULL JOIN

-- Task 8: Top 10 sellers by GMV (only sellers with at least 100 orders)
-- Tables: order_items (seller_id, price) + orders (order_status), matched on order_id
-- Filter: no canceled, no unavailable (same as Task 6)
-- Show per seller: seller_id, number of distinct orders, GMV (2 decimals), AOV (2 decimals)
-- Keep only sellers with 100 or more distinct orders
-- Sort: GMV, biggest first. Top 10 only
SELECT oi.seller_id,
    COUNT(distinct oi.order_id) as num_orders,
    ROUND(sum(oi.price),2) as gmv,
    ROUND(SUM(oi.price)/COUNT(distinct oi.order_id),2) as aov
FROM orders as o
INNER JOIN order_items as oi 
    ON o.order_id=oi.order_id
WHERE o.order_status<>'canceled' and o.order_status<>'unavailable'
GROUP BY oi.seller_id
HAVING COUNT(distinct oi.order_id)>=100
ORDER BY gmv desc 
LIMIT 10;

-- Task 9: Orders that have NO items
-- Tables: orders (LEFT table, keep all) + order_items, matched on order_id
-- Part A: count ALL rows that the LEFT JOIN returns (one number)
-- Part B: count only the orders with no matching item row (one number)
SELECT COUNT(*) as num_rows
FROM orders as o
LEFT JOIN order_items as oi 
    ON o.order_id=oi.order_id;

SELECT COUNT(*) as num_rows
FROM orders as o
LEFT JOIN order_items as oi 
    ON o.order_id=oi.order_id
WHERE oi.order_item_id is null;


-- Task 10: Order status of the 775 orders with no items
-- Same LEFT JOIN + IS NULL filter as Task 9 Part B
-- Show: order_status, number of orders
-- Sort: number of orders, biggest first

SELECT o.order_status, 
    count(*) as num_orders
FROM orders as o
LEFT JOIN order_items as oi 
    ON o.order_id=oi.order_id
WHERE oi.order_item_id is null
GROUP BY o.order_status
ORDER BY num_orders desc;


-- Task 11: RIGHT and FULL JOIN row counts
-- Tables: orders (left) + order_items (right), matched on order_id
-- Part A: RIGHT JOIN, count all rows (one number)
-- Part B: FULL JOIN, count all rows (one number)
-- Compare both with INNER (112,650) and LEFT (113,425)
SELECT count(*) as num_order_items
FROM orders as o 
RIGHT JOIN order_items as oi 
    ON o.order_id=oi.order_id;

SELECT count(*) as num_order_items
FROM orders as o 
FULL JOIN order_items as oi 
    ON o.order_id=oi.order_id;


-- Task 12: Join mistake on purpose: fan-out
-- Part A: true total of price, from order_items ALONE (no join, no filter). Show: total (2 decimals)
-- Part B: order_items INNER JOIN order_payments, matched on order_id
--         Show: number of rows, and total of price (2 decimals), in one row
-- Compare Part B with Part A
SELECT round(SUM(price),2) as total_price
FROM order_items;

select count(*) as num_rows,
    sum(oi.price) total_price
FROM order_items as oi 
INNER JOIN order_payments as op 
    ON oi.order_id=op.order_id;