USE ecommerce_analysis;

-- Olist has no customer signup timestamp; first purchase is used as the cohort month.
WITH first_purchase AS (
    SELECT
        c.customer_unique_id,
        MIN(DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01')) AS cohort_month
    FROM customers AS c
    JOIN orders AS o
        ON o.customer_id = c.customer_id
    GROUP BY c.customer_unique_id
),
customer_activity AS (
    SELECT DISTINCT
        c.customer_unique_id,
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01') AS activity_month
    FROM customers AS c
    JOIN orders AS o
        ON o.customer_id = c.customer_id
),
cohort_activity AS (
    SELECT
        fp.cohort_month,
        ca.activity_month,
        TIMESTAMPDIFF(
            MONTH,
            STR_TO_DATE(fp.cohort_month, '%Y-%m-%d'),
            STR_TO_DATE(ca.activity_month, '%Y-%m-%d')
        ) AS month_offset,
        COUNT(DISTINCT fp.customer_unique_id) AS active_customers
    FROM first_purchase AS fp
    JOIN customer_activity AS ca
        ON ca.customer_unique_id = fp.customer_unique_id
    WHERE ca.activity_month >= fp.cohort_month
    GROUP BY fp.cohort_month, ca.activity_month
),
cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(DISTINCT customer_unique_id) AS cohort_customers
    FROM first_purchase
    GROUP BY cohort_month
)
SELECT
    activity.cohort_month,
    activity.activity_month,
    activity.month_offset,
    sizes.cohort_customers,
    activity.active_customers,
    ROUND(100 * activity.active_customers / sizes.cohort_customers, 2)
        AS retention_percent
FROM cohort_activity AS activity
JOIN cohort_sizes AS sizes
    ON sizes.cohort_month = activity.cohort_month
WHERE activity.month_offset BETWEEN 0 AND 12
ORDER BY activity.cohort_month, activity.month_offset;
