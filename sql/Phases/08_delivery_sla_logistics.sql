USE ecommerce_analysis;

-- The Olist tables do not include a carrier identifier, so results are order/state-level.
WITH delivered_orders AS (
    SELECT
        o.order_id,
        c.customer_state,
        o.order_delivered_carrier_date,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date,
        DATEDIFF(
            o.order_delivered_customer_date,
            o.order_estimated_delivery_date
        ) AS delivery_variance_days
    FROM orders AS o
    JOIN customers AS c
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)
SELECT
    customer_state,
    COUNT(*) AS delivered_orders,
    SUM(CASE WHEN delivery_variance_days <= 0 THEN 1 ELSE 0 END) AS on_time_orders,
    ROUND(
        100 * SUM(CASE WHEN delivery_variance_days <= 0 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0),
        2
    ) AS on_time_delivery_rate_percent,
    ROUND(AVG(delivery_variance_days), 2) AS average_variance_days,
    ROUND(AVG(GREATEST(delivery_variance_days, 0)), 2) AS average_late_days,
    MAX(GREATEST(delivery_variance_days, 0)) AS worst_delay_days
FROM delivered_orders
GROUP BY customer_state
ORDER BY on_time_delivery_rate_percent ASC, average_late_days DESC;

SELECT
    order_id,
    customer_state,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,
    DATEDIFF(
        order_delivered_customer_date,
        order_delivered_carrier_date
    ) AS carrier_to_customer_days,
    DATEDIFF(
        order_delivered_customer_date,
        order_estimated_delivery_date
    ) AS estimated_date_variance_days
FROM orders AS o
JOIN customers AS c
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
ORDER BY estimated_date_variance_days DESC;
