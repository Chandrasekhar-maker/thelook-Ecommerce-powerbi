
CREATE TABLE order_items (
    id int, order_id int, user_id int, product_id int,
    inventory_item_id int, status text, created_at text,
    shipped_at text, delivered_at text, returned_at text,
    sale_price numeric
);

CREATE TABLE products (
    id int, cost numeric, category text, name text, brand text,
    retail_price numeric, department text, sku text, distribution_center_id int
);

CREATE TABLE users (
    id int, first_name text, last_name text, email text, age int,
    gender text, state text, street_address text, postal_code text, city text,
    country text, latitude numeric, longitude numeric,
    traffic_source text, created_at text
);


CREATE OR REPLACE VIEW clean_order_items AS
SELECT order_id, user_id, product_id, status, sale_price,
       LEFT(NULLIF(created_at, ''), 10)::date   AS order_date,
       LEFT(NULLIF(shipped_at, ''), 10)::date   AS shipped_date,
       LEFT(NULLIF(delivered_at, ''), 10)::date AS delivered_date
FROM order_items;

CREATE OR REPLACE VIEW clean_products AS
SELECT id,
       COALESCE(NULLIF(TRIM(name), ''), 'Unknown')  AS name,
       category,
       COALESCE(NULLIF(TRIM(brand), ''), 'Unknown') AS brand,
       department,
       cost,
       retail_price
FROM products;

CREATE OR REPLACE VIEW clean_users AS
SELECT id, age, gender, country, traffic_source,
       LEFT(NULLIF(created_at, ''), 10)::date AS signup_date,
       CASE
           WHEN age IS NULL THEN 'Unknown'
           WHEN age < 25 THEN 'Under 25'
           WHEN age < 35 THEN '25-34'
           WHEN age < 45 THEN '35-44'
           WHEN age < 55 THEN '45-54'
           ELSE '55+'
       END AS age_group
FROM users;