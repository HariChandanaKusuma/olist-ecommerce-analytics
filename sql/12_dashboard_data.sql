-- Task 35: One row per order, for the Excel dashboard (slicers: State, Year)
-- Use the same orders as GMV (no canceled, no unavailable)
-- For each order show: the month, the year, the customer's state,
-- the order's GMV, late (1 = late, 0 = on time, empty = not delivered),
-- and the review score
-- Check: 98,199 rows, and the GMV column adds up to R$13,494,400.74
WITH cte as (
SELECT order_id, round(avg(review_score),1) as review
from order_reviews
GROUP BY order_id
),
cte1 as (
SELECT o.order_id as orders,
    cast(o.order_purchase_timestamp as date) as order_timestamp,
    c.customer_state as state,
    round(sum(oi.price),2) as GMV,
    CASE WHEN cast(o.order_delivered_customer_date as date) > cast(o.order_estimated_delivery_date as date)
             THEN 'late' 
        when cast(o.order_delivered_customer_date as date) <= cast(o.order_estimated_delivery_date as date)
            THEN 'on_time'
        else 'not delivered' end as delivery_time,
    cte.review
FROM orders as o
    JOIN order_items as oi on o.order_id = oi.order_id
    LEFT JOIN customers as c on o.customer_id = c.customer_id
    left join cte as cte on o.order_id=cte.order_id
WHERE o.order_status<>'canceled' and o.order_status<>'unavailable'
GROUP BY orders, state, review
)
SELECT cast(date_trunc('month', order_timestamp) as date) as month,
    extract(year FROM date_trunc('month', order_timestamp)) as year,
    state,
    GMV,
    CASE WHEN delivery_time='late' then 1 
    when delivery_time='on_time' then 0 end as late,
    review
from cte1;


WITH cte as (
SELECT order_id, round(avg(review_score),1) as review
from order_reviews
GROUP BY order_id
),
cte1 as (
SELECT o.order_id as orders,
    cast(o.order_purchase_timestamp as date) as order_timestamp,
    c.customer_state as state,
    round(sum(oi.price),2) as GMV,
    CASE WHEN cast(o.order_delivered_customer_date as date) > cast(o.order_estimated_delivery_date as date)
             THEN 'late' 
        when cast(o.order_delivered_customer_date as date) <= cast(o.order_estimated_delivery_date as date)
            THEN 'on_time'
        else 'not delivered' end as delivery_time,
    cte.review
FROM orders as o
    JOIN order_items as oi on o.order_id = oi.order_id
    LEFT JOIN customers as c on o.customer_id = c.customer_id
    left join cte as cte on o.order_id=cte.order_id
WHERE o.order_status<>'canceled' and o.order_status<>'unavailable'
GROUP BY orders, state, review
)
SELECT SUM(gmv)
FROM cte1;