USE ecommerce_analysis;

WITH customer_metrics AS (
    SELECT
        c.customer_unique_id,
        DATEDIFF(
            (SELECT MAX(order_purchase_timestamp) FROM orders),
            MAX(o.order_purchase_timestamp)
        ) AS recency_days,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(i.price) AS monetary_value
    FROM customers AS c
    JOIN orders AS o
        ON o.customer_id = c.customer_id
    JOIN items AS i
        ON i.order_id = o.order_id
    GROUP BY c.customer_unique_id
),
frequency_scores AS (
    SELECT
        *,
        CASE
            WHEN frequency = 1 THEN 1
            ELSE NTILE(5) OVER (
                PARTITION BY CASE WHEN frequency = 1 THEN 1 ELSE 0 END
                ORDER BY frequency
            )
        END AS frequency_score
    FROM customer_metrics
),
rfm_scores AS (
    SELECT
        *,
        6 - NTILE(5) OVER (ORDER BY recency_days) AS recency_score,
        NTILE(5) OVER (ORDER BY monetary_value) AS monetary_score
    FROM frequency_scores
)
SELECT
    customer_unique_id,
    recency_days,
    frequency,
    ROUND(monetary_value, 2) AS monetary_value,
    recency_score,
    frequency_score,
    monetary_score,
    CASE
        WHEN frequency = 1 AND recency_score >= 4 AND monetary_score >= 4
            THEN 'High-Value One-Time'
        WHEN frequency > 1 AND recency_score >= 4
             AND frequency_score >= 4 AND monetary_score >= 4
            THEN 'Champions'
        WHEN frequency > 1 AND recency_score >= 3 AND frequency_score >= 3
            THEN 'Repeat Customers'
        WHEN recency_score <= 2 AND monetary_score >= 4
            THEN 'High-Value At Risk'
        WHEN recency_score <= 2
            THEN 'At Risk'
        ELSE 'Regular Customers'
    END AS customer_segment
FROM rfm_scores
ORDER BY monetary_value DESC;
