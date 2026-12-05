-- Task 27 (Q1 MoM): How much did GMV grow or fall each month
--                   compared with the month before?
-- Tables: orders, order_items 
-- Months: 2017-01 to 2018-08 only (exclude canceled + unavailable)
-- Show: month, gmv, previous month gmv, MoM % (1 decimal place)
-- Check: 20 rows; first row MoM = NULL; peak month = Nov 2017
WITH cte1 as (
SELECT date_trunc('month', o.order_purchase_timestamp) as months,
    round(sum(price),2) as gmv
FROM orders as o 
    JOIN order_items as oi on o.order_id=oi.order_id
where o.order_purchase_timestamp >= '2017-01-01' and o.order_purchase_timestamp < '2018-09-01'
    and o.order_status<>'canceled' and o.order_status<>'unavailable'
GROUP BY months
),
cte2 as ( 
SELECT months,
    gmv,
    lag(gmv) over (ORDER BY months) as prev_gmv
FROM cte1
)
SELECT months, gmv, prev_gmv,
    ROUND((gmv - prev_gmv) * 100/ prev_gmv,2) as mom_pct
from cte2
ORDER BY mom_pct DESC NULLS last;




-- Task 28: What is the running total of GMV month by month,
--          and in which month did it first pass R$5 million?
-- Tables: orders, order_items
-- Months: 2017-01 to 2018-08 only (exclude canceled + unavailable)
-- Show: month, gmv, running gmv, total gmv (oldest month first)
-- Check: 20 rows; last running gmv = total gmv
WITH cte1 as (
SELECT date_trunc('month', o.order_purchase_timestamp) as month,
    round(sum(oi.price),2) as gmv
FROM orders as o 
    JOIN order_items as oi on o.order_id = oi.order_id
where o.order_purchase_timestamp>='2017-01-01' and o.order_purchase_timestamp<'2018-09-01'
    and o.order_status<>'canceled' and o.order_status<>'unavailable'
GROUP BY month
)
SELECT month, gmv,
    sum(gmv) over (order by month) as running_gmv,
    sum(gmv) over() as total_gmv
FROM cte1
ORDER BY month;