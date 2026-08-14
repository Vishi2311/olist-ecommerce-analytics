SELECT 
    ROUND(SUM(price)::numeric, 2) AS total_revenue
FROM olist.order_items;

SELECT COUNT(DISTINCT order_id) AS total_orders
FROM olist.orders;

SELECT COUNT(DISTINCT customer_unique_id) AS total_customers
FROM olist.customers;

SELECT ROUND(
    SUM(price)::numeric / COUNT(DISTINCT order_id),
    2
) AS average_order_value
FROM olist.order_items;

SELECT 
    ROUND(
        SUM(oi.price)::numeric /
        COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value
FROM olist.order_items oi
JOIN olist.orders o
    ON oi.order_id = o.order_id;

SELECT 
    SUM(price) AS total_revenue,
    COUNT(DISTINCT order_id) AS total_orders
FROM olist.order_items;

SELECT 
    SUM(price)::numeric / COUNT(DISTINCT order_id) AS exact_aov
FROM olist.order_items;

SELECT ROUND(SUM(payment_value)::numeric, 2) AS total_payment_value
FROM olist.order_payments;

WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS order_count
    FROM olist.orders
    GROUP BY customer_id
)
SELECT
    COUNT(*) FILTER (WHERE order_count > 1) AS repeat_customers,
    COUNT(*) AS total_customers,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE order_count > 1) / COUNT(*),
        2
    ) AS repeat_customer_percentage
FROM customer_orders;

SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS order_count
FROM olist.orders o
JOIN olist.customers c
    ON o.customer_id = c.customer_id
GROUP BY c.customer_unique_id
HAVING COUNT(DISTINCT o.order_id) > 1
ORDER BY order_count DESC
LIMIT 10;

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM olist.orders o
    JOIN olist.customers c
        ON o.customer_id = c.customer_id
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) FILTER (WHERE order_count > 1) AS repeat_customers,
    COUNT(*) AS total_customers,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE order_count > 1) / COUNT(*),
        2
    ) AS repeat_customer_percentage
FROM customer_orders;

SELECT
    ROUND(AVG(review_score)::numeric, 2) AS average_review_score
FROM olist.order_reviews;

SELECT
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE order_delivered_customer_date <= order_estimated_delivery_date
        ) / COUNT(*),
        2
    ) AS on_time_delivery_percentage
FROM olist.orders
WHERE order_delivered_customer_date IS NOT NULL;


SELECT ROUND(
    AVG(
        order_delivered_customer_date::date
        - order_estimated_delivery_date::date
    ),
    2
) AS average_delivery_delay
FROM olist.orders
WHERE order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;


SELECT
    ROUND(SUM(price)::numeric, 2) AS total_revenue,
    COUNT(DISTINCT order_id) AS total_orders
FROM olist.order_items;

SELECT
    ROUND(SUM(payment_value)::numeric, 2) AS total_payment_value
FROM olist.order_payments;

SELECT
    COUNT(DISTINCT customer_unique_id) AS total_customers
FROM olist.customers;

SELECT COUNT(DISTINCT order_id) AS total_orders
FROM olist.orders;

SELECT
    payment_type,
    COUNT(*) AS payment_transactions
FROM olist.order_payments
GROUP BY payment_type
ORDER BY payment_transactions DESC;

SELECT
    review_score,
    COUNT(*) AS review_count
FROM olist.order_reviews
GROUP BY review_score
ORDER BY review_score;

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'olist'
ORDER BY table_name;

SELECT
    ROUND(SUM(price)::numeric, 2) AS total_revenue
FROM olist.order_items;

SELECT
    COUNT(DISTINCT order_id) AS total_orders
FROM olist.orders;

SELECT
    COUNT(DISTINCT customer_unique_id) AS total_customers
FROM olist.customers;

SELECT
    ROUND(
        SUM(oi.price)::numeric /
        COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value
FROM olist.order_items oi
JOIN olist.orders o
    ON oi.order_id = o.order_id;

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM olist.orders o
    JOIN olist.customers c
        ON o.customer_id = c.customer_id
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) FILTER (WHERE order_count > 1) AS repeat_customers,
    COUNT(*) AS total_customers,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE order_count > 1)
        / COUNT(*),
        2
    ) AS repeat_customer_percentage
FROM customer_orders;

SELECT
    COALESCE(t.product_category_name_english, 'Unknown') AS category,
    ROUND(SUM(oi.price)::numeric, 2) AS revenue
FROM olist.order_items oi
JOIN olist.products p
    ON oi.product_id = p.product_id
LEFT JOIN olist.product_category_translation t
    ON p.product_category_name = t.product_category_name
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;

SELECT
    oi.seller_id,
    ROUND(SUM(oi.price)::numeric, 2) AS revenue
FROM olist.order_items oi
GROUP BY oi.seller_id
ORDER BY revenue DESC
LIMIT 10;

SELECT
    COALESCE(t.product_category_name_english, 'Unknown') AS category,
    COUNT(*) AS items_sold
FROM olist.order_items oi
JOIN olist.products p
    ON oi.product_id = p.product_id
LEFT JOIN olist.product_category_translation t
    ON p.product_category_name = t.product_category_name
GROUP BY category
ORDER BY items_sold DESC
LIMIT 10;


SELECT
    payment_type,
    COUNT(*) AS transactions,
    ROUND(SUM(payment_value)::numeric, 2) AS payment_value
FROM olist.order_payments
GROUP BY payment_type
ORDER BY payment_value DESC;

SELECT
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE order_delivered_customer_date <= order_estimated_delivery_date
        ) / COUNT(*),
        2
    ) AS on_time_delivery_percentage
FROM olist.orders
WHERE order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;


SELECT
    ROUND(
        AVG(
            order_delivered_customer_date::date
            - order_estimated_delivery_date::date
        ),
        2
    ) AS average_delivery_variance
FROM olist.orders
WHERE order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;

SELECT
    ROUND(AVG(review_score)::numeric, 2) AS average_review_score
FROM olist.order_reviews;


SELECT
    TO_CHAR(DATE_TRUNC('month', o.order_purchase_timestamp), 'YYYY-MM') AS month,
    ROUND(SUM(oi.price)::numeric, 2) AS revenue
FROM olist.orders o
JOIN olist.order_items oi
    ON o.order_id = oi.order_id
GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)
ORDER BY month;


SELECT
    TO_CHAR(DATE_TRUNC('month', order_purchase_timestamp), 'YYYY-MM') AS month,
    COUNT(DISTINCT order_id) AS orders
FROM olist.orders
GROUP BY DATE_TRUNC('month', order_purchase_timestamp)
ORDER BY month;



SELECT
    TO_CHAR(DATE_TRUNC('month', o.order_purchase_timestamp), 'YYYY-MM') AS month,
    ROUND(SUM(p.payment_value)::numeric, 2) AS payment_value
FROM olist.orders o
JOIN olist.order_payments p
    ON o.order_id = p.order_id
GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)
ORDER BY month;