-- Task 18 (warm-up): Which customer states have 5,000 or more orders?
-- Tables: orders, customers (join on customer_id)
-- Show: customer_state, number of orders (alias: total_orders)
-- Keep: only states with 5,000+ orders
-- Sort: most orders first
SELECT c.customer_state as state,
    count(*) as total_orders
FROM orders as o 
left join customers as c 
    on o.customer_id = c.customer_id
GROUP BY c.customer_state 
having count(*)>=5000
ORDER BY total_orders desc;




-- Task 19: What % of total GMV does each price band bring?
-- Tables: order_items, orders (exclude canceled + unavailable = our GMV rule)
-- Steps:
--   1. Write the total-GMV query on its own and run it.
--      It must give 13,494,400.74
--   2. Copy your D11 GMV-per-band query (the CASE price bands)
--   3. Add a column pct_of_gmv = band GMV x 100 / (your step-1 query as a subquery),
--      rounded to 1 decimal
-- Show: price_band, gmv, pct_of_gmv
-- Sort: biggest gmv first
-- Check: the pct_of_gmv values add up to about 100

--part 1
SELECT
    round(sum(oi.price),2) as gmv
FROM orders as o 
    right join order_items as oi 
    on o.order_id = oi.order_id
WHERE o.order_status<>'canceled' and o.order_status<>'unavailable';

--part 2
SELECT
    CASE
        WHEN oi.price<100 THEN 'budget'
        WHEN oi.price<500 THEN 'standard'
        ELSE 'premium'
    end as price_band,
    round(sum(oi.price),2) as gmv,
    round(sum(oi.price)/(SELECT
        sum(oi.price) as gmv
        FROM orders as o 
            right join order_items as oi 
            on o.order_id = oi.order_id
        WHERE o.order_status<>'canceled' and o.order_status<>'unavailable')*100,1)  as pct_of_gmv
FROM orders as o 
    right join order_items as oi 
    on o.order_id = oi.order_id
WHERE o.order_status<>'canceled' and o.order_status<>'unavailable'
group by price_band
ORDER BY pct_of_gmv desc;




-- Task 20: Rewrite Task 19 using a CTE (GMV rule written only ONCE)
-- Tables: order_items, orders
-- Steps:
--   1. CTE named valid_items: join order_items + orders,
--      exclude canceled + unavailable,
--      keep columns: order_id, price, and price_band (your CASE)
--   2. Run the inside of the CTE alone first (LIMIT 5) to check it
--   3. Main query: FROM valid_items, group by price_band,
--      show gmv and pct_of_gmv (subquery total also FROM valid_items)
-- Show: price_band, gmv, pct_of_gmv
-- Sort: biggest gmv first
-- Check: same numbers as Task 19 (50.8 / 27.3 / 21.9)
WITH valid_items AS(
    SELECT oi.order_id,
        oi.price,
       CASE WHEN oi.price<100 THEN 'budget'
            WHEN oi.price<500 THEN 'standard'
            ELSE 'premium'
        end as price_band
    FROM orders as o 
    right join order_items as oi 
        on o.order_id=oi.order_id
    WHERE o.order_status<>'canceled' and o.order_status<>'unavailable'
)
SELECT price_band,
    round(sum(price),2) as gmv,
    round(sum(price)/(SELECT sum(price) FROM valid_items) * 100,1) as pct_of_gmv
FROM valid_items
GROUP BY price_band
ORDER BY pct_of_gmv desc;




-- Task 21: GMV by category (English names), first try with INNER JOINs
-- Tables: order_items, orders, products, category_translation
--   products -> category_translation on product_category_name
-- Steps:
--   1. CTE named category_gmv:
--      join all 4 tables with INNER JOIN,
--      exclude canceled + unavailable,
--      group by product_category_name_english,
--      show: category (alias), gmv (rounded 2)
--   2. Main query: SELECT the SUM of gmv FROM category_gmv
--      (one number = the total of all categories)
-- Check: compare that one number with our GMV 13,494,400.74
WITH category_gmv as (
    SELECT product_category_name_english as category,
        round(sum(oi.price),2) as gmv
    FROM order_items as oi
        inner JOIN orders as o on oi.order_id = o.order_id
        inner join products as pd ON oi.product_id = pd.product_id
        inner join category_translation as ct ON ct.product_category_name = pd.product_category_name
    where o.order_status<>'canceled' and o.order_status<>'unavailable'
    GROUP BY category
)
SELECT sum(gmv)
FROM category_gmv;




-- Task 22 (Q2): GMV and orders by category, with NO lost rows
-- Tables: same 4 as Task 21
-- Steps:
--   1. Copy Task 21. Change ONLY the category_translation join to LEFT JOIN
--      (products can stay INNER: every item has a product, FK)
--   2. Category column: COALESCE the English name to 'unknown', alias: category
--   3. Add a column orders = number of DISTINCT orders
--   4. Run the SUM check again -> must be 13,494,400.74
--   5. Then change the main query to show the categories instead:
--      category, gmv, orders - biggest gmv first, top 10
-- Check: 'unknown' should have GMV = 178,572.55
WITH category_gmv as (
    SELECT coalesce(product_category_name_english,'unknown') as category,
        round(sum(oi.price),2) as gmv,
        count(distinct oi.order_id) as orders
    FROM order_items as oi
        inner JOIN orders as o on oi.order_id = o.order_id
        inner join products as pd ON oi.product_id = pd.product_id
        LEFT join category_translation as ct ON ct.product_category_name = pd.product_category_name
    where o.order_status<>'canceled' and o.order_status<>'unavailable'
    GROUP BY category
)
SELECT category, gmv, orders
FROM category_gmv
ORDER BY gmv DESC
limit 10;