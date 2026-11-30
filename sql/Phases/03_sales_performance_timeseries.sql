USE ecommerce_analysis;

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(i.price) AS revenue
    FROM orders AS o
    JOIN items AS i
        ON i.order_id = o.order_id
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
),
monthly_kpis AS (
    SELECT
        sales_month,
        total_orders,
        revenue,
        revenue / NULLIF(total_orders, 0) AS average_order_value
    FROM monthly_sales
),
month_comparison AS (
    SELECT
        *,
        LAG(total_orders) OVER (ORDER BY sales_month) AS prior_month_orders,
        LAG(revenue) OVER (ORDER BY sales_month) AS prior_month_revenue,
        LAG(average_order_value) OVER (ORDER BY sales_month) AS prior_month_aov
    FROM monthly_kpis
)
SELECT
    sales_month,
    total_orders,
    ROUND(revenue, 2) AS revenue,
    ROUND(average_order_value, 2) AS average_order_value,
    total_orders - prior_month_orders AS order_change,
    ROUND(revenue - prior_month_revenue, 2) AS revenue_change,
    ROUND(
        100 * (revenue - prior_month_revenue) / NULLIF(prior_month_revenue, 0),
        2
    ) AS revenue_change_percent,
    ROUND(average_order_value - prior_month_aov, 2) AS aov_change,
    ROUND(
        100 * (average_order_value - prior_month_aov) / NULLIF(prior_month_aov, 0),
        2
    ) AS aov_change_percent
FROM month_comparison
ORDER BY sales_month;
