-- Task 29 (Q4): What % of delivered orders arrived late,
--               and which states are the worst?
-- Tables: orders, customers
-- Only delivered orders that have a delivered date
-- Late = delivered date (date only) after the estimated date
-- Step 1: one national number (delivered orders, late orders, late %)
-- Step 2: same per customer state, worst late % first
-- Check: Step 2 has 27 rows; late + on-time = delivered in every row
with cte1 as ( 
SELECT c.customer_id as customer,
    cast(o.order_delivered_customer_date as date) as delivered,
    cast(o.order_estimated_delivery_date as date) as estimated,
    c.customer_state as state
FROM orders as o 
    join customers as c 
    on o.customer_id = c.customer_id
WHERE o.order_status = 'delivered' 
    and o.order_delivered_customer_date is not null
),
cte2 as (
SELECT state,
    count(*) as orders_delivered,
    sum(CASE WHEN delivered>estimated then 1 else 0 end) as late_deliveries,
    sum(cASE WHEN delivered>estimated then 0 else 1 end) as on_time
FROM cte1 
GROUP BY state
)
SELECT state, 
    orders_delivered,
    late_deliveries,
    on_time,
    late_deliveries+on_time as sum_check,
    round(late_deliveries*100.00/orders_delivered,2) as late_pct
FROM cte2
ORDER BY late_pct desc;





-- Task 31 (Q5): Do late orders get lower review scores?
-- Tables: orders, order_reviews
-- Only delivered orders that have a delivered date (same as Task 29)
-- Step 1: label each order 'late' or 'on time' (date only)
-- Step 2: per label: orders, average review score (2 decimals)
-- Step 3: per label: % of reviews that are 1 or 2 stars (1 decimal)
-- Check: 2 rows; late orders ≈ 6,500, on time ≈ 90,000
with cte1 as ( 
SELECT o.order_id as orders,
    cast(o.order_delivered_customer_date as date) as delivered,
    cast(o.order_estimated_delivery_date as date) as estimated,
    orv.review_score
FROM orders as o 
    join order_reviews as orv
    on o.order_id = orv.order_id
WHERE o.order_status = 'delivered' 
    and o.order_delivered_customer_date is not null
),
cte2 as (
SELECT orders,
    case when delivered>estimated then 'late' else 'on_time' end as delivery_time,
    review_score
from cte1
)
SELECT delivery_time,
    count(*) as num_orders,
    round(avg(review_score),1) as avg_review,
    round(sum(case when review_score <=2 then 1 else 0 end) *100.0/ count(*),1) as low_review_pct
FROM cte2
GROUP BY delivery_time;





-- Task 32: For delivered orders, is there a link between
--          how many days delivery took and the star rating?
-- Tables: orders, order_reviews
-- Delivery days = delivered date minus purchase date (dates only)
-- Same orders as Task 31 (delivered, with a delivered date)
-- Result should look like (1 row):
--   orders  | correlation
--   ?       | ?   (between -1 and 1, 2 decimals)
with cte1 as (
SELECT o.order_id,
    cast(o.order_delivered_customer_date as date) - cast(o.order_purchase_timestamp as date) as delivery_days,
    orv.review_score
FROM orders as o 
    JOIN order_reviews as orv 
    ON orv.order_id = o.order_id
WHERE o.order_status='delivered' and o.order_delivered_customer_date is not null
)
SELECT count(*) as orders,
    round(corr(delivery_days, review_score)::NUMERIC,2) as r
from cte1;



-- Task 33: Is the star rating linked to how many days
--          an order arrived before or after the PROMISED date?
-- Tables: orders, order_reviews
-- Days vs promise = delivered date minus estimated date (dates only)
--   (+3 = 3 days late, -5 = 5 days early)
-- Same orders as Task 32
-- Result should look like (1 row):
--   orders  | correlation
--   ?       | ?   (2 decimals)
with cte1 as (
SELECT o.order_id,
    cast(o.order_delivered_customer_date as date) - cast(o.order_estimated_delivery_date as date) as delivery_days,
    orv.review_score
FROM orders as o 
    JOIN order_reviews as orv 
    ON orv.order_id = o.order_id
WHERE o.order_status='delivered' and o.order_delivered_customer_date is not null
)
SELECT count(*) as orders,
    round(corr(delivery_days, review_score)::NUMERIC,2) as r
from cte1;