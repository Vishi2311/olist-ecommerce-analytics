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
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM olist.customers c
JOIN olist.orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_unique_id
ORDER BY total_orders DESC;


SELECT
    customer_type,
    COUNT(*) AS customers
FROM (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders,
        CASE
            WHEN COUNT(DISTINCT o.order_id) = 1 THEN 'One-time Customer'
            WHEN COUNT(DISTINCT o.order_id) BETWEEN 2 AND 3 THEN 'Repeat Customer'
            ELSE 'Frequent Customer'
        END AS customer_type
    FROM olist.customers c
    JOIN olist.orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
) customer_segments
GROUP BY customer_type
ORDER BY customers DESC;


WITH customer_order_counts AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM olist.customers c
    JOIN olist.orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),

customer_revenue AS (
    SELECT
        c.customer_unique_id,
        coc.total_orders,
        CASE
            WHEN coc.total_orders = 1 THEN 'One-time Customer'
            WHEN coc.total_orders BETWEEN 2 AND 3 THEN 'Repeat Customer'
            ELSE 'Frequent Customer'
        END AS customer_type,
        SUM(oi.price) AS revenue
    FROM olist.customers c
    JOIN olist.orders o
        ON c.customer_id = o.customer_id
    JOIN customer_order_counts coc
        ON c.customer_unique_id = coc.customer_unique_id
    JOIN olist.order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        c.customer_unique_id,
        coc.total_orders
)

SELECT
    customer_type,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM customer_revenue
GROUP BY customer_type
ORDER BY total_revenue DESC;

WITH customer_order_counts AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM olist.customers c
    JOIN olist.orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),

customer_revenue AS (
    SELECT
        c.customer_unique_id,
        coc.total_orders,
        CASE
            WHEN coc.total_orders = 1 THEN 'One-time Customer'
            WHEN coc.total_orders BETWEEN 2 AND 3 THEN 'Repeat Customer'
            ELSE 'Frequent Customer'
        END AS customer_type,
        SUM(oi.price) AS revenue
    FROM olist.customers c
    JOIN olist.orders o
        ON c.customer_id = o.customer_id
    JOIN customer_order_counts coc
        ON c.customer_unique_id = coc.customer_unique_id
    JOIN olist.order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        c.customer_unique_id,
        coc.total_orders
)

SELECT
    customer_type,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM customer_revenue
GROUP BY customer_type
ORDER BY total_revenue DESC;


WITH customer_order_counts AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM olist.customers c
    JOIN olist.orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),

customer_revenue AS (
    SELECT
        c.customer_unique_id,
        coc.total_orders,
        CASE
            WHEN coc.total_orders = 1 THEN 'One-time Customer'
            WHEN coc.total_orders BETWEEN 2 AND 3 THEN 'Repeat Customer'
            ELSE 'Frequent Customer'
        END AS customer_type,
        SUM(oi.price) AS revenue
    FROM olist.customers c
    JOIN olist.orders o
        ON c.customer_id = o.customer_id
    JOIN customer_order_counts coc
        ON c.customer_unique_id = coc.customer_unique_id
    JOIN olist.order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        c.customer_unique_id,
        coc.total_orders
)

SELECT
    customer_type,
    COUNT(*) AS customers,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(AVG(revenue), 2) AS avg_revenue_per_customer
FROM customer_revenue
GROUP BY customer_type
ORDER BY avg_revenue_per_customer DESC;


WITH category_revenue AS (
    SELECT
        pct.product_category_name_english AS category,
        SUM(oi.price) AS revenue
    FROM olist.order_items oi
    JOIN olist.products p
        ON oi.product_id = p.product_id
    JOIN olist.product_category_translation pct
        ON p.product_category_name = pct.product_category_name
    GROUP BY pct.product_category_name_english
)

SELECT
    category,
    ROUND(revenue, 2) AS revenue,
    RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM category_revenue
ORDER BY revenue_rank;


WITH category_revenue AS (
    SELECT
        pct.product_category_name_english AS category,
        SUM(oi.price) AS revenue
    FROM olist.order_items oi
    JOIN olist.products p
        ON oi.product_id = p.product_id
    JOIN olist.product_category_translation pct
        ON p.product_category_name = pct.product_category_name
    GROUP BY pct.product_category_name_english
)

SELECT
    category,
    ROUND(revenue, 2) AS revenue,
    RANK() OVER (ORDER BY revenue DESC) AS rank_number,
    ROW_NUMBER() OVER (ORDER BY revenue DESC) AS row_number
FROM category_revenue
ORDER BY revenue DESC;

WITH seller_revenue AS (
    SELECT
        oi.seller_id,
        SUM(oi.price) AS revenue
    FROM olist.order_items oi
    GROUP BY oi.seller_id
)

SELECT
    seller_id,
    ROUND(revenue, 2) AS revenue,
    RANK() OVER (ORDER BY revenue DESC) AS seller_rank
FROM seller_revenue
ORDER BY seller_rank
LIMIT 10;

SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(price), 2) AS revenue,
    ROUND(AVG(price), 2) AS avg_item_price
FROM olist.order_items
GROUP BY seller_id
ORDER BY total_orders DESC
LIMIT 10;

WITH customer_spending AS (
    SELECT
        c.customer_unique_id,
        SUM(oi.price) AS total_spending
    FROM olist.customers c
    JOIN olist.orders o
        ON c.customer_id = o.customer_id
    JOIN olist.order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
)

SELECT
    customer_unique_id,
    ROUND(total_spending, 2) AS total_spending,
    RANK() OVER (ORDER BY total_spending DESC) AS spending_rank
FROM customer_spending
ORDER BY spending_rank
LIMIT 10;


SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp) AS month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
    ROUND(SUM(oi.price), 2) AS revenue
FROM olist.orders o
JOIN olist.customers c
    ON o.customer_id = c.customer_id
JOIN olist.order_items oi
    ON o.order_id = oi.order_id
GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)
ORDER BY month;


WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp) AS month,
        SUM(oi.price) AS revenue
    FROM olist.orders o
    JOIN olist.order_items oi
        ON o.order_id = oi.order_id
    GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)
)

SELECT
    month,
    ROUND(revenue, 2) AS revenue,
    ROUND(
        LAG(revenue) OVER (ORDER BY month),
        2
    ) AS previous_month_revenue,
    ROUND(
        100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
        / NULLIF(LAG(revenue) OVER (ORDER BY month), 0),
        2
    ) AS revenue_growth_percentage
FROM monthly_revenue
ORDER BY month;

WITH customer_first_order AS (
    SELECT
        c.customer_unique_id,
        MIN(o.order_purchase_timestamp) AS first_order_date
    FROM olist.customers c
    JOIN olist.orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)

SELECT
    DATE_TRUNC('month', first_order_date) AS first_order_month,
    COUNT(*) AS new_customers
FROM customer_first_order
GROUP BY DATE_TRUNC('month', first_order_date)
ORDER BY first_order_month;

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM olist.customers c
    JOIN olist.orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)

SELECT
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE total_orders > 1) AS repeat_customers,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE total_orders > 1)
        / COUNT(*),
        2
    ) AS repeat_customer_rate
FROM customer_orders;


WITH customer_order_dates AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        DATE_TRUNC('month', o.order_purchase_timestamp) AS order_month,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
        ) AS order_number
    FROM olist.customers c
    JOIN olist.orders o
        ON c.customer_id = o.customer_id
),

repeat_orders AS (
    SELECT
        order_month,
        COUNT(DISTINCT customer_unique_id) AS repeat_customers
    FROM customer_order_dates
    WHERE order_number > 1
    GROUP BY order_month
)

SELECT
    order_month,
    repeat_customers
FROM repeat_orders
ORDER BY order_month;


SELECT
    r.review_score,
    COUNT(DISTINCT o.order_id) AS orders,
    ROUND(
        AVG(
            EXTRACT(EPOCH FROM (
                o.order_delivered_customer_date
                - o.order_purchase_timestamp
            )) / 86400
        ), 2
    ) AS avg_delivery_days
FROM olist.orders o
JOIN olist.order_reviews r
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY r.review_score
ORDER BY r.review_score;


SELECT
    CASE
        WHEN o.order_delivered_customer_date
             <= o.order_estimated_delivery_date
        THEN 'On Time'
        ELSE 'Late'
    END AS delivery_status,
    r.review_score,
    COUNT(*) AS review_count
FROM olist.orders o
JOIN olist.order_reviews r
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY
    delivery_status,
    r.review_score
ORDER BY
    delivery_status,
    r.review_score;


SELECT
    CASE
        WHEN o.order_delivered_customer_date
             <= o.order_estimated_delivery_date
        THEN 'On Time'
        ELSE 'Late'
    END AS delivery_status,
    COUNT(*) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM olist.orders o
JOIN olist.order_reviews r
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY delivery_status
ORDER BY avg_review_score DESC;


SELECT
    pct.product_category_name_english AS category,
    COUNT(r.review_id) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM olist.order_reviews r
JOIN olist.orders o
    ON r.order_id = o.order_id
JOIN olist.order_items oi
    ON o.order_id = oi.order_id
JOIN olist.products p
    ON oi.product_id = p.product_id
JOIN olist.product_category_translation pct
    ON p.product_category_name = pct.product_category_name
GROUP BY pct.product_category_name_english
HAVING COUNT(r.review_id) >= 100
ORDER BY avg_review_score DESC;


WITH category_metrics AS (
    SELECT
        pct.product_category_name_english AS category,
        SUM(oi.price) AS revenue,
        COUNT(r.review_id) AS total_reviews,
        AVG(r.review_score) AS avg_review_score
    FROM olist.order_items oi
    JOIN olist.products p
        ON oi.product_id = p.product_id
    JOIN olist.product_category_translation pct
        ON p.product_category_name = pct.product_category_name
    JOIN olist.orders o
        ON oi.order_id = o.order_id
    JOIN olist.order_reviews r
        ON o.order_id = r.order_id
    GROUP BY pct.product_category_name_english
)

SELECT
    category,
    ROUND(revenue, 2) AS revenue,
    total_reviews,
    ROUND(avg_review_score, 2) AS avg_review_score
FROM category_metrics
WHERE total_reviews >= 500
ORDER BY revenue DESC;


WITH seller_metrics AS (
    SELECT
        oi.seller_id,
        SUM(oi.price) AS revenue,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        COUNT(r.review_id) AS total_reviews,
        AVG(r.review_score) AS avg_review_score
    FROM olist.order_items oi
    JOIN olist.orders o
        ON oi.order_id = o.order_id
    JOIN olist.order_reviews r
        ON o.order_id = r.order_id
    GROUP BY oi.seller_id
)

SELECT
    seller_id,
    ROUND(revenue, 2) AS revenue,
    total_orders,
    total_reviews,
    ROUND(avg_review_score, 2) AS avg_review_score
FROM seller_metrics
WHERE total_reviews >= 100
ORDER BY revenue DESC
LIMIT 20;


SELECT
    o.order_id,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    ROUND(
        EXTRACT(
            EPOCH FROM (
                o.order_delivered_customer_date
                - o.order_estimated_delivery_date
            )
        ) / 86400,
        2
    ) AS delay_days
FROM olist.orders o
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
  AND o.order_delivered_customer_date > o.order_estimated_delivery_date
ORDER BY delay_days DESC
LIMIT 10;

SELECT
    COUNT(*) AS late_orders,
    ROUND(
        AVG(
            EXTRACT(
                EPOCH FROM (
                    o.order_delivered_customer_date
                    - o.order_estimated_delivery_date
                )
            ) / 86400
        ),
        2
    ) AS avg_delay_days,
    ROUND(
        MAX(
            EXTRACT(
                EPOCH FROM (
                    o.order_delivered_customer_date
                    - o.order_estimated_delivery_date
                )
            ) / 86400
        ),
        2
    ) AS max_delay_days
FROM olist.orders o
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
  AND o.order_delivered_customer_date > o.order_estimated_delivery_date;

  SELECT
    payment_type,
    COUNT(*) AS payment_count,
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    ROUND(AVG(payment_value), 2) AS avg_payment_value
FROM olist.order_payments
GROUP BY payment_type
ORDER BY total_payment_value DESC;

SELECT
    payment_installments,
    COUNT(*) AS payment_count,
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    ROUND(AVG(payment_value), 2) AS avg_payment_value
FROM olist.order_payments
GROUP BY payment_installments
ORDER BY payment_installments;

WITH category_metrics AS (
    SELECT
        pct.product_category_name_english AS category,
        SUM(oi.price) AS revenue,
        AVG(r.review_score) AS avg_review_score
    FROM olist.order_items oi
    JOIN olist.products p
        ON oi.product_id = p.product_id
    JOIN olist.product_category_translation pct
        ON p.product_category_name = pct.product_category_name
    JOIN olist.orders o
        ON oi.order_id = o.order_id
    JOIN olist.order_reviews r
        ON o.order_id = r.order_id
    GROUP BY pct.product_category_name_english
)

SELECT
    category,
    ROUND(revenue, 2) AS revenue,
    ROUND(avg_review_score, 2) AS avg_review_score
FROM category_metrics
ORDER BY revenue DESC
LIMIT 10;
7

WITH seller_performance AS (
    SELECT
        oi.seller_id,
        SUM(oi.price) AS revenue,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        AVG(r.review_score) AS avg_rating
    FROM olist.order_items oi
    JOIN olist.orders o
        ON oi.order_id = o.order_id
    JOIN olist.order_reviews r
        ON o.order_id = r.order_id
    GROUP BY oi.seller_id
)

SELECT
    seller_id,
    ROUND(revenue, 2) AS revenue,
    total_orders,
    ROUND(avg_rating, 2) AS avg_rating,
    RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM seller_performance
WHERE total_orders >= 100
ORDER BY revenue_rank
LIMIT 10;

