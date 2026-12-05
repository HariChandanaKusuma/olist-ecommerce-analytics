-- Fix: 2 categories used in products are missing from category_translation
--   (pc_gamer: 3 products, portateis_cozinha_e_preparadores_de_alimentos: 10 products).
-- Without them, the foreign key products -> category_translation would fail.
-- English names written by me, in the same style as the table (lowercase_with_underscores).

insert into category_translation (product_category_name, product_category_name_english)
values
('pc_gamer', 'pc_gamer'),
('portateis_cozinha_e_preparadores_de_alimentos', 'portable kitchen / food preparers');
select count(*) from category_translation;


UPDATE category_translation
SET product_category_name_english = 'portable_kitchen_food_preparers'
WHERE product_category_name = 'portateis_cozinha_e_preparadores_de_alimentos';

select * from category_translation
where product_category_name in ('pc_gamer', 'portateis_cozinha_e_preparadores_de_alimentos');


ALTER TABLE order_items
ADD FOREIGN KEY(order_id) REFERENCES orders(order_id);

ALTER TABLE order_reviews
ADD FOREIGN KEY(order_id) REFERENCES orders(order_id);

ALTER TABLE order_payments
ADD FOREIGN KEY(order_id) REFERENCES orders(order_id);

ALTER TABLE orders
ADD FOREIGN KEY(customer_id) REFERENCES customers(customer_id);

ALTER TABLE order_items
ADD FOREIGN KEY(seller_id) REFERENCES sellers(seller_id);

ALTER TABLE order_items
ADD FOREIGN KEY(product_id) REFERENCES products(product_id);
 
ALTER TABLE products
ADD FOREIGN KEY(product_category_name) REFERENCES category_translation(product_category_name);




-- check: list all FKs (expect 7, no duplicates).
select conrelid::regclass as child_table, conname as fk_name
from pg_constraint
where contype = 'f'
order by 1, 2;

--==To Drop Duplicate FKs (if any) in the future, use the following template:==
--ALTER TABLE <child_table>
--DROP CONSTRAINT <fk_name_ending_in_1>;
