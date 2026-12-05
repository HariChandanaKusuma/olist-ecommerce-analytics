-- Day 9: Aggregates, GROUP BY, HAVING
-- Task 1: Summary of all payments: number of rows, total, average, smallest and biggest payment_value
--to check for headers:
SELECT *
FROM order_payments
LIMIT 2;
--Solution
SELECT count(*) as num_of_rows,
    count(payment_value) as num_of_paid_rows,
    sum(payment_value) as total_sales,
    round(avg(payment_value),2) as avg_payment_value,
    min(payment_value) as smallest_payment,
    max(payment_value) as highest_payment
FROM order_payments;


-- Task 2: For each payment_type: number of payment rows, total payment_value, average payment_value (2 decimals), biggest total first
SELECT payment_type,
    count(*) as num_of_payments,
    sum(payment_value) as total_payment_value,
    round(avg(payment_value),2) as avg_payment_value,
    max(payment_value) as biggest_payment_value
FROM order_payments
GROUP BY payment_type
ORDER BY total_payment_value desc;


-- Task 3: Test the voucher "top-up" idea
-- Idea: a voucher covers only part of the price, so customers pay the rest with a 2nd payment.
-- Question: among 2nd, 3rd, 4th... payments (payment_sequential >= 2), which payment_type is used most?
-- Show: payment_type and number of payment rows, most rows first
select payment_type, 
    count(*) as num_of_payment_rows
FROM order_payments
where payment_sequential >= 2
group by payment_type
ORDER BY num_of_payment_rows desc;

-- Explore: the order with 29 payments
select order_id, payment_type 
FROM order_payments
where payment_sequential = 29;

-- Explore (step 2): all payments of the order with 29 payments (order_id 'fa65dad1b0e818e3ccc5cb0e39231352')
-- Question: did the customer pay with many small vouchers?
-- Show: payment_sequential, payment_type, payment_value, sorted 1 → 29
select payment_sequential, payment_type, payment_value 
FROM order_payments
where order_id = 'fa65dad1b0e818e3ccc5cb0e39231352'
order by payment_sequential;


-- Task 4: Orders paid in many parts
-- Question: which orders have MORE than 10 payment rows?
-- Show: order_id and number of payment rows, most rows first
SELECT order_id, 
    COUNT(*) as num_of_payment_rows
from order_payments
GROUP BY order_id
HAVING count(*)>10
ORDER BY num_of_payment_rows DESC;