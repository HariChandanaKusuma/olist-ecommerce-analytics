-- Task 30 (Q6): What % of customers bought more than once,
--               and who are the most valuable customers?
-- Tables: customers, orders, order_items
-- Exclude canceled + unavailable orders
-- Step 1: orders and GMV per real customer (one row per person)
-- Step 2: one row: all customers, repeat customers (2+ orders), repeat %
-- Step 3: top 10 customers by GMV (show their orders too)
-- Check: one-time + repeat = all customers;
--        1 order with 3 items still counts as 1 order
with cte1 as (
    SELECT c.customer_unique_id,
        count(distinct o.order_id) as num_orders,
        round(sum(oi.price),2) as gmv
    FROM order_items as oi 
        join orders as o on o.order_id = oi.order_id
        join customers as c on o.customer_id = c.customer_id
    where o.order_status<>'canceled' and o.order_status<> 'unavailable'
    GROUP BY c.customer_unique_id
),
cte2 as (
    SELECT
        COUNT(*) as num_customers,
        sum(case when num_orders >= 2 then 1 else 0 end) as repeat_customers
    FROM cte1
)
SELECT num_customers, repeat_customers,
    round(repeat_customers*100.00/num_customers,1) as repeat_rate
from cte2;

with cte1 as (
    SELECT c.customer_unique_id as customer,
        count(distinct o.order_id) as num_orders,
        round(sum(oi.price),2) as gmv
    FROM order_items as oi 
        join orders as o on o.order_id = oi.order_id
        join customers as c on o.customer_id = c.customer_id
    where o.order_status<>'canceled' and o.order_status<> 'unavailable'
    GROUP BY c.customer_unique_id
)
SELECT customer, num_orders, gmv 
from cte1
ORDER BY gmv DESC
limit 10;





-- Task 34 (Q8): Do people who split a credit card payment into
--               many instalments spend more per payment?
-- Table: order_payments (credit card payments only)
-- Put each payment in a group by number of instalments:
--   1 or less = 'paid at once', 2 to 5 = '2-5', 6 or more = '6+'
-- Result should look like (3 rows, smallest group first):
--   instalment_group | payments | avg_payment | total_paid
--   paid at once     | ?        | ?           | ?
--   2-5              | ?        | ?           | ?
--   6+               | ?        | ?           | ?
-- Check: payments in the 3 groups add up to all credit card payments
SELECT 
    case when payment_installments<=1 then 'paid_at_once'
         when payment_installments>=2 and payment_installments<=5 then '2-5'
         else '6+'
         end as num_installments,
    count(payment_value) as payments,
    round(avg(payment_value),2) as avg_payment,
    round(sum(payment_value),2) as total_payment
FROM order_payments
where payment_type='credit_card'
group by num_installments;
