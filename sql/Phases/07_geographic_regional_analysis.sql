USE ecommerce_analysis;

WITH state_sales AS (
    SELECT
        c.customer_state,
        COUNT(DISTINCT o.order_id) AS total_orders,
        COUNT(DISTINCT c.customer_unique_id) AS total_customers,
        SUM(i.price) AS total_revenue
    FROM customers AS c
    JOIN orders AS o
        ON o.customer_id = c.customer_id
    JOIN items AS i
        ON i.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_state
)
SELECT
    COALESCE(s.customer_state_full, sales.customer_state) AS customer_state,
    sales.total_orders,
    sales.total_customers,
    ROUND(sales.total_revenue, 2) AS total_revenue,
    ROUND(sales.total_revenue / NULLIF(sales.total_orders, 0), 2) AS revenue_per_order,
    ROUND(
        100 * sales.total_revenue / NULLIF(SUM(sales.total_revenue) OVER (), 0),
        2
    ) AS revenue_contribution_percent
FROM state_sales AS sales
LEFT JOIN state_names AS s
    ON s.customer_state = sales.customer_state
ORDER BY sales.total_revenue DESC;

SELECT
    c.customer_state,
    c.customer_city,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT c.customer_unique_id) AS total_customers,
    ROUND(SUM(i.price), 2) AS total_revenue,
    ROUND(SUM(i.price) / NULLIF(COUNT(DISTINCT o.order_id), 0), 2)
        AS revenue_per_order
FROM customers AS c
JOIN orders AS o
    ON o.customer_id = c.customer_id
JOIN items AS i
    ON i.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state, c.customer_city
ORDER BY total_revenue DESC;
