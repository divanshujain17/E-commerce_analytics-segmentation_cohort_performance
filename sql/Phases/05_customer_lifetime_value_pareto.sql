USE ecommerce_analysis;

WITH customer_revenue AS (
    SELECT
        c.customer_unique_id,
        SUM(i.price) AS lifetime_revenue
    FROM customers AS c
    JOIN orders AS o
        ON o.customer_id = c.customer_id
    JOIN items AS i
        ON i.order_id = o.order_id
    GROUP BY c.customer_unique_id
),
ranked_customers AS (
    SELECT
        customer_unique_id,
        lifetime_revenue,
        ROW_NUMBER() OVER (ORDER BY lifetime_revenue DESC, customer_unique_id) AS customer_rank,
        COUNT(*) OVER () AS customer_count,
        SUM(lifetime_revenue) OVER () AS total_revenue,
        SUM(lifetime_revenue) OVER (
            ORDER BY lifetime_revenue DESC, customer_unique_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_revenue
    FROM customer_revenue
),
pareto_totals AS (
    SELECT
        *,
        SUM(
            CASE
                WHEN customer_rank <= CEILING(customer_count * 0.20)
                    THEN lifetime_revenue
                ELSE 0
            END
        ) OVER () AS top_20_percent_revenue
    FROM ranked_customers
)
SELECT
    customer_unique_id,
    ROUND(lifetime_revenue, 2) AS lifetime_revenue,
    customer_rank,
    ROUND(cumulative_revenue, 2) AS cumulative_revenue,
    ROUND(100 * cumulative_revenue / NULLIF(total_revenue, 0), 2)
        AS cumulative_revenue_percent,
    ROUND(top_20_percent_revenue, 2) AS top_20_percent_revenue,
    ROUND(100 * top_20_percent_revenue / NULLIF(total_revenue, 0), 2)
        AS top_20_percent_customer_revenue_share
FROM pareto_totals
ORDER BY customer_rank;
