-- Task 23: Rank sellers by GMV
-- Tables: order_items, orders
-- Step 1 (CTE called seller_gmv): GMV per seller = SUM(price),
--         excluding canceled + unavailable orders
-- Step 2 (main query): show seller_id, gmv, and 3 new columns:
--         ROW_NUMBER, RANK, DENSE_RANK (biggest GMV = 1)
-- Show: top 10 sellers, biggest GMV first
WITH seller_gmv as (
    SELECT oi.seller_id as seller,
        round(sum(oi.price),2) as gmv
    FROM orders as o 
        inner JOIN order_items as oi on o.order_id = oi.order_id
    WHERE o.order_status<>'canceled' and o.order_status<>'unavailable'
    GROUP BY seller 
)
SELECT seller, 
    gmv,
    row_number() OVER (ORDER BY gmv desc) as row_num,
    rank() OVER (ORDER BY gmv desc) as rnk,
    dense_rank() over (ORDER BY gmv desc) as dense_rnk
from seller_gmv
ORDER BY gmv desc 
limit 10;




-- Task 24: What is the #1 category (by GMV) in each customer state?
-- Tables: order_items, orders, customers, products, category_translation
-- Show: state, category, gmv - biggest gmv first
-- Check: 27 rows (one per state)
with state_gmv as (
    SELECT customers.customer_state as state ,
    coalesce(ct.product_category_name_english, 'unknown') as category,
    round(SUM(oi.price),2) as gmv
FROM order_items as oi 
    inner JOIN orders as o on o.order_id = oi.order_id
    inner join customers on o.customer_id = customers.customer_id
    inner join products on oi.product_id = products.product_id
    left join category_translation as ct ON ct.product_category_name = products.product_category_name
WHERE o.order_status<>'canceled' and o.order_status<>'unavailable'
GROUP BY customers.customer_state, ct.product_category_name_english
),
state_gmv2 as(
    SELECT state,
        category,
        gmv,
        dense_rank() OVER (PARTITION by state ORDER BY gmv desc) as rnk
    FROM state_gmv
)
SELECT state, category, gmv 
FROM state_gmv2
WHERE rnk=1
ORDER BY gmv desc;




-- Task 25 (Q3): How many sellers have sales, and what % of GMV
--               comes from the top 10% of sellers?
-- Tables: order_items, orders
-- Steps:
--   1. GMV per seller (exclude canceled + unavailable)
--   2. Rank the sellers, biggest GMV = 1
--   3. Keep only the top 10% of sellers -> their GMV as a % of total GMV
-- Show: total sellers, top-10% sellers, their GMV, % of total GMV
-- Check: GMV of ALL sellers together = 13,494,400.74
WITH seller_gmv as (
SELECT oi.seller_id as seller,
    round(sum(oi.price),2) as gmv
FROM orders as o 
JOIN order_items as oi on o.order_id = oi.order_id
WHERE o.order_status<>'canceled' and o.order_status<>'unavailable'
GROUP BY oi.seller_id
),
row_num as (
SELECT seLler,
    gmv,
    row_number() OVER (ORDER BY gmv desc) as rnk
FROM seller_gmv 
)
SELECT (SELECT COUNT(*) from row_num)as total_sellers,
    COUNT(*) as top_sellers,
    sum(gmv) as top_gmv,
    round(sum(gmv)*100/(SELECT sum(gmv) from row_num),1) as top_pct_of_gmv
FROM row_num
where rnk<=(SELECT count(*) FROM row_num) * 0.1;

