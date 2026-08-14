CREATE SCHEMA olist

CREATE TABLE olist.customers (
    customer_id VARCHAR(32),
    customer_unique_id VARCHAR(32),
    customer_zip_code_prefix INTEGER,
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);

SELECT COUNT(*) AS total_customers
FROM olist.customers;

SELECT *
FROM olist.customers
LIMIT 10;

CREATE TABLE olist.orders (
    order_id VARCHAR(32),
    customer_id VARCHAR(32),
    order_status VARCHAR(20),
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);

SELECT COUNT(*) AS total_orders
FROM olist.orders;

SELECT
    order_status,
    COUNT(*) AS total_orders
FROM olist.orders
GROUP BY order_status
ORDER BY total_orders DESC;

CREATE TABLE olist.order_items (
    order_id VARCHAR(32),
    order_item_id INTEGER,
    product_id VARCHAR(32),
    seller_id VARCHAR(32),
    shipping_limit_date TIMESTAMP,
    price NUMERIC(10,2),
    freight_value NUMERIC(10,2)
);

SELECT COUNT(*) AS total_order_items
FROM olist.order_items;

CREATE TABLE olist.products (
    product_id VARCHAR(32),
    product_category_name VARCHAR(100),
    product_name_length INTEGER,
    product_description_length INTEGER,
    product_photos_qty INTEGER,
    product_weight_g INTEGER,
    product_length_cm INTEGER,
    product_height_cm INTEGER,
    product_width_cm INTEGER
);

SELECT COUNT(*) AS total_products
FROM olist.products;

CREATE TABLE olist.sellers (
    seller_id VARCHAR(32),
    seller_zip_code_prefix INTEGER,
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);

SELECT COUNT(*) AS total_sellers
FROM olist.sellers;

CREATE TABLE olist.order_payments (
    order_id VARCHAR(32),
    payment_sequential INTEGER,
    payment_type VARCHAR(30),
    payment_installments INTEGER,
    payment_value NUMERIC(10,2)
);

SELECT COUNT(*) AS total_payment_records
FROM olist.order_payments;

CREATE TABLE olist.order_reviews (
    review_id VARCHAR(32),
    order_id VARCHAR(32),
    review_score INTEGER,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);

SELECT COUNT(*) AS total_reviews
FROM olist.order_reviews;

CREATE TABLE olist.geolocation (
    geolocation_zip_code_prefix INTEGER,
    geolocation_lat NUMERIC(10,7),
    geolocation_lng NUMERIC(10,7),
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(10)
);

SELECT COUNT(*) AS total_geolocation_records
FROM olist.geolocation;

CREATE TABLE olist.product_category_translation (
    product_category_name VARCHAR(100),
    product_category_name_english VARCHAR(100)
);

SELECT COUNT(*) AS total_categories
FROM olist.product_category_translation;


SELECT 'customers' AS table_name, COUNT(*) AS rows FROM olist.customers
UNION ALL
SELECT 'orders', COUNT(*) FROM olist.orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM olist.order_items
UNION ALL
SELECT 'products', COUNT(*) FROM olist.products
UNION ALL
SELECT 'sellers', COUNT(*) FROM olist.sellers
UNION ALL
SELECT 'order_payments', COUNT(*) FROM olist.order_payments
UNION ALL
SELECT 'order_reviews', COUNT(*) FROM olist.order_reviews
UNION ALL
SELECT 'geolocation', COUNT(*) FROM olist.geolocation
UNION ALL
SELECT 'category_translation', COUNT(*) FROM olist.product_category_translation;


SELECT 
    ROUND(SUM(price), 2) AS total_revenue
FROM olist.order_items;

SELECT 
    ROUND(SUM(freight_value), 2) AS total_freight
FROM olist.order_items;

SELECT 
    ROUND(SUM(price) / COUNT(DISTINCT order_id), 2) AS average_order_value
FROM olist.order_items;

SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp) AS month,
    ROUND(SUM(oi.price), 2) AS revenue
FROM olist.orders o
JOIN olist.order_items oi
    ON o.order_id = oi.order_id
GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)
ORDER BY month;

SELECT
    pct.product_category_name_english AS category,
    ROUND(SUM(oi.price), 2) AS revenue
FROM olist.order_items oi
JOIN olist.products p
    ON oi.product_id = p.product_id
JOIN olist.product_category_translation pct
    ON p.product_category_name = pct.product_category_name
GROUP BY pct.product_category_name_english
ORDER BY revenue DESC;

SELECT
    c.customer_state AS state,
    ROUND(SUM(oi.price), 2) AS revenue
FROM olist.orders o
JOIN olist.customers c
    ON o.customer_id = c.customer_id
JOIN olist.order_items oi
    ON o.order_id = oi.order_id
GROUP BY c.customer_state
ORDER BY revenue DESC;

SELECT
    oi.seller_id,
    ROUND(SUM(oi.price), 2) AS revenue
FROM olist.order_items oi
GROUP BY oi.seller_id
ORDER BY revenue DESC
LIMIT 10;

SELECT
    pct.product_category_name_english AS category,
    ROUND(SUM(oi.price), 2) AS revenue
FROM olist.order_items oi
JOIN olist.products p
    ON oi.product_id = p.product_id
JOIN olist.product_category_translation pct
    ON p.product_category_name = pct.product_category_name
GROUP BY pct.product_category_name_english
ORDER BY revenue DESC
LIMIT 10;

SELECT
    ROUND(
        AVG(
            EXTRACT(EPOCH FROM (
                order_delivered_customer_date - order_purchase_timestamp
            )) / 86400
        ), 2
    ) AS avg_delivery_days
FROM olist.orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;

SELECT
    COUNT(*) AS total_delivered_orders,
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date > order_estimated_delivery_date
    ) AS late_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE order_delivered_customer_date > order_estimated_delivery_date
        ) / COUNT(*),
        2
    ) AS late_delivery_percentage
FROM olist.orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;

SELECT
    c.customer_state AS state,
    ROUND(
        AVG(
            EXTRACT(EPOCH FROM (
                o.order_delivered_customer_date -
                o.order_purchase_timestamp
            )) / 86400
        ), 2
    ) AS avg_delivery_days
FROM olist.orders o
JOIN olist.customers c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY avg_delivery_days DESC;
