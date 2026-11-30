USE ecommerce_analysis;

SELECT
    order_status,
    COUNT(*) AS orders,
    ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS order_share_percent
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

SELECT
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_status = 'canceled' THEN 1 ELSE 0 END) AS canceled_orders,
    ROUND(
        100 * SUM(CASE WHEN order_status = 'canceled' THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate_percent,
    SUM(CASE WHEN order_approved_at IS NULL THEN 1 ELSE 0 END) AS missing_approval_timestamp,
    SUM(CASE WHEN order_delivered_carrier_date IS NULL THEN 1 ELSE 0 END)
        AS missing_carrier_handoff_timestamp,
    SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END)
        AS missing_customer_delivery_timestamp
FROM orders;

SELECT
    order_id,
    order_status,
    TIMESTAMPDIFF(MINUTE, order_purchase_timestamp, order_approved_at) / 60
        AS purchase_to_approval_hours,
    TIMESTAMPDIFF(HOUR, order_approved_at, order_delivered_carrier_date)
        AS approval_to_carrier_hours,
    TIMESTAMPDIFF(
        HOUR,
        order_delivered_carrier_date,
        order_delivered_customer_date
    ) AS carrier_to_customer_hours,
    TIMESTAMPDIFF(HOUR, order_purchase_timestamp, order_delivered_customer_date)
        AS purchase_to_delivery_hours
FROM orders
WHERE order_status = 'delivered'
ORDER BY purchase_to_delivery_hours DESC;
