-- 01_create_tables.sql
-- Creates the Olist tables in database "olist" and loads the raw CSVs.
-- CSVs are copied to /Users/Shared/olist because the PostgreSQL server
-- runs as a separate Mac user and can't read the Desktop folder.

-- ===== orders =====
-- One row per order. PK = order_id.
-- NOT NULL on purchase + estimated dates: checked, 0 blanks; every order has them.
-- Delivery dates allowed blank: undelivered orders have no date.
-- Expected rows: 99,441 (matches Excel + CSV)
create table orders 
    (
    order_id varchar(50) primary key, 
    customer_id varchar(50) not null, 
    order_status varchar(50) not null, 
    order_purchase_timestamp TIMESTAMP not null, 
    order_approved_at TIMESTAMP, 
    order_delivered_carrier_date TIMESTAMP, 
    order_delivered_customer_date TIMESTAMP, 
    order_estimated_delivery_date TIMESTAMP not null
    );

copy orders
from '/Users/Shared/olist/olist_orders_dataset.csv'
with (format csv, header true);

select * 
from orders 
limit 5;




-- ===== customers =====
-- One row per order's customer record. PK = customer_id (new id for every order).
-- customer_unique_id = the real person; use it to count customers / repeat buyers.
-- Zip stored as varchar, not a number, so leading zeros survive (e.g. 09790).
-- Expected rows: 99,441 (= orders, one customer_id per order)

create table customers
( 
    customer_id varchar(50) primary key,
    customer_unique_id varchar(50) not null,
    customer_zip_code_prefix varchar(10),
    customer_city varchar(100),
    customer_state varchar(100)
);

copy customers
from '/Users/Shared/olist/olist_customers_dataset.csv'
with (format csv, header true);

select * 
from customers
limit 5;




-- ===== sellers =====
-- One row per seller. PK = seller_id.
-- Zip as varchar to keep leading zeros (Excel D3 lost them for 1,027 sellers).
-- Expected rows: 3,095 (matches Excel + CSV)

create table sellers
(
    seller_id varchar(50) primary key,
    seller_zip_code_prefix varchar(10),
    seller_city varchar(100),
    seller_state varchar(100)
);

copy sellers
from '/Users/Shared/olist/olist_sellers_dataset.csv'
with (format csv, header true);

select *
from sellers
limit 5;





-- ===== category_translation =====
-- Portuguese category name -> English. One row per category, so PK = category name.
-- Expected rows: 71 (wc -l shows 71 because the last line has no line break)

CREATE TABLE category_translation
(
    product_category_name varchar(100) primary key,
    product_category_name_english varchar(100)
);

copy category_translation
from '/Users/Shared/olist/product_category_name_translation.csv'
with (format csv, header true);

select *
from category_translation
limit 5;




-- ===== products =====
-- One row per product. PK = product_id.
-- No NOT NULL on other columns: 610 products have blank category/details.
-- Renamed source typo "lenght" -> "length"; COPY matches columns by position, not name.
-- Expected rows: 32,951

CREATE TABLE products
(
    product_id varchar(50) primary key,
    product_category_name varchar(100),
    product_name_length int,
    product_description_length int,
    product_photos_qty int,
    product_weight_g int,
    product_length_cm int,
    product_height_cm int,
    product_width_cm int
);

copy products
from '/Users/Shared/olist/olist_products_dataset.csv'
with (format csv, header true);

select *
from products
limit 5;




-- ===== order_items =====
-- One row per item in an order; an order with 3 items has 3 rows.
-- order_id repeats here, so PK = (order_id, order_item_id) (composite key).
-- decimal(10,2) for price/freight: exact money, no rounding errors.
-- Expected rows: 112,650

CREATE TABLE order_items
(
    order_id varchar(50),
    order_item_id int,
    product_id varchar(50),
    seller_id varchar(50),
    shipping_limit_date TIMESTAMP,
    price decimal(10,2),
    freight_value decimal(10,2),
    primary key (order_id, order_item_id)
 );

copy order_items
from '/Users/Shared/olist/olist_order_items_dataset.csv'
with (format csv, header true);

select *
from order_items
limit 5;








-- ===== order_payments =====
-- One row per payment for an order; an order with 3 payments has 3 rows
-- order_id repeats here, so PK = (order_id, payment_sequential) (composite key).
-- decimal(10,2) for payment amounts: exact money, no rounding errors  
-- Expected rows: 103,886 (wc -l 103,887 - 1 header)

CREATE TABLE order_payments
(
    order_id varchar(50),
    payment_sequential int,
    payment_type varchar(50),
    payment_installments int,
    payment_value decimal(10,2),
    primary key (order_id, payment_sequential)
);

COPY order_payments
FROM '/Users/Shared/olist/olist_order_payments_dataset.csv'
WITH (format csv, header true);

select *
from order_payments
limit 5;








-- ===== order_reviews =====
-- One row = one review attached to one order.
-- review_id AND order_id both repeat (1 review -> many orders from one checkout: 789;
--   1 order -> 2-3 reviews, customer reviewed again: 547), so PK = (review_id, order_id).
-- review_score = 1-5 stars; NOT NULL: 0 blanks, score is the required part of the survey.
-- review_comment_title/message = optional text; message = TEXT (length unknown).
-- Expected rows: 99,224. wc -l says 104,720 because review text has line breaks
--   inside quotes (1 record = several lines). Verified with a CSV reader.


CREATE TABLE order_reviews
(
    review_id varchar(50),
    order_id varchar(50),
    review_score int not null,
    review_comment_title varchar(255),
    review_comment_message text,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP,
    primary key (review_id, order_id)
);

COPY order_reviews
FROM '/Users/Shared/olist/olist_order_reviews_dataset.csv'
WITH (format csv, header true);





-- ===== geolocation =====
-- Lookup table: zip code prefix (5 digits) -> map points (lat/lng), city, state.
-- NOT customer/seller addresses (Olist hid those); many points per zip area.
-- NO primary key: every column repeats (~19k prefixes, ~50 points each),
--   and ~262k rows are exact duplicates. Run COPY only ONCE (no PK to stop doubles).
-- zip prefix = VARCHAR to keep leading zeros (e.g. '01037').
-- lat/lng = FLOAT: measurements, need all decimals (DECIMAL(10,2) would move the point ~1 km).
-- state = VARCHAR(2): always a 2-letter code (SP, RJ...); a longer value means bad data -> load fails.
-- NOT NULL on all 5 columns: profiled 0 blanks; a map point without zip/lat/lng/city/state is useless.
-- Links to customers/sellers by zip prefix; 157 customer prefixes are missing here.
-- Expected rows: 1,000,163 (wc -l 1,000,164 - 1 header; no multi-line text here).

CREATE TABLE geolocation
(
    geolocation_zip_code_prefix varchar(10) not null,
    geolocation_lat float not null,
    geolocation_lng float not null,
    geolocation_city varchar(100) not null,
    geolocation_state varchar(2) not null
);

COPY geolocation
FROM '/Users/Shared/olist/olist_geolocation_dataset.csv'
WITH (format csv, header true);

-- after check: expect 1,000,163
select count(*)
from geolocation;

select *
from geolocation
limit 5;