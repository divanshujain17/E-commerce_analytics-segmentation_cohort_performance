USE ecommerce_analysis;

WITH order_fulfillment AS (
    SELECT
        o.order_id,
        DATEDIFF(
            o.order_delivered_customer_date,
            o.order_estimated_delivery_date
        ) AS delivery_variance_days,
        SUM(i.freight_value) AS freight_total
    FROM orders AS o
    LEFT JOIN items AS i
        ON i.order_id = o.order_id
    WHERE o.order_delivered_customer_date IS NOT NULL
    GROUP BY
        o.order_id,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date
)
SELECT
    r.review_score,
    CASE
        WHEN fulfillment.delivery_variance_days IS NULL THEN 'Unknown'
        WHEN fulfillment.delivery_variance_days <= 0 THEN 'On time or early'
        WHEN fulfillment.delivery_variance_days <= 3 THEN '1-3 days late'
        WHEN fulfillment.delivery_variance_days <= 7 THEN '4-7 days late'
        ELSE 'More than 7 days late'
    END AS delivery_delay_bucket,
    COUNT(*) AS review_count,
    ROUND(AVG(fulfillment.delivery_variance_days), 2) AS average_delivery_variance_days,
    ROUND(AVG(fulfillment.freight_total), 2) AS average_freight_total
FROM reviews AS r
LEFT JOIN order_fulfillment AS fulfillment
    ON fulfillment.order_id = r.order_id
GROUP BY r.review_score, delivery_delay_bucket
ORDER BY r.review_score, delivery_delay_bucket;

SELECT
    r.review_score,
    r.review_comment_title,
    r.review_comment_message,
    o.order_id,
    DATEDIFF(
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date
    ) AS delivery_variance_days,
    order_freight.freight_total
FROM reviews AS r
JOIN orders AS o
    ON o.order_id = r.order_id
LEFT JOIN (
    SELECT order_id, SUM(freight_value) AS freight_total
    FROM items
    GROUP BY order_id
) AS order_freight
    ON order_freight.order_id = o.order_id
WHERE r.review_score IN (1, 2)
ORDER BY delivery_variance_days DESC;
