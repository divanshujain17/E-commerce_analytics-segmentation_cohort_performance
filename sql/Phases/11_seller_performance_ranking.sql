USE ecommerce_analysis;

WITH seller_order_sales AS (
    SELECT
        i.seller_id,
        i.order_id,
        SUM(i.price) AS order_revenue
    FROM items AS i
    GROUP BY i.seller_id, i.order_id
),
seller_summary AS (
    SELECT
        s.seller_id,
        s.seller_city,
        s.seller_state,
        COUNT(DISTINCT sales.order_id) AS orders,
        SUM(sales.order_revenue) AS revenue
    FROM sellers AS s
    LEFT JOIN seller_order_sales AS sales
        ON sales.seller_id = s.seller_id
    GROUP BY s.seller_id, s.seller_city, s.seller_state
)
SELECT
    seller_id,
    seller_city,
    seller_state,
    orders,
    ROUND(revenue, 2) AS revenue,
    DENSE_RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM seller_summary
ORDER BY revenue_rank, seller_id;

WITH seller_orders AS (
    SELECT DISTINCT seller_id, order_id
    FROM items
),
seller_delivery AS (
    SELECT
        seller_orders.seller_id,
        seller_orders.order_id,
        o.order_status,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date
    FROM seller_orders
    JOIN orders AS o
        ON o.order_id = seller_orders.order_id
),
seller_reviews AS (
    SELECT
        seller_orders.seller_id,
        AVG(r.review_score) AS average_review_score,
        SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END) AS low_score_reviews,
        COUNT(r.review_id) AS reviews
    FROM seller_orders
    LEFT JOIN reviews AS r
        ON r.order_id = seller_orders.order_id
    GROUP BY seller_orders.seller_id
)
SELECT
    delivery.seller_id,
    COUNT(*) AS seller_orders,
    SUM(
        CASE
            WHEN delivery.order_status = 'delivered'
             AND delivery.order_delivered_customer_date IS NOT NULL
             AND delivery.order_estimated_delivery_date IS NOT NULL
                THEN 1
            ELSE 0
        END
    ) AS sla_evaluable_delivered_orders,
    SUM(
        CASE
            WHEN delivery.order_status = 'delivered'
             AND delivery.order_delivered_customer_date IS NOT NULL
             AND delivery.order_estimated_delivery_date IS NOT NULL
             AND delivery.order_delivered_customer_date >
                 delivery.order_estimated_delivery_date
                THEN 1
            ELSE 0
        END
    ) AS late_delivered_orders,
    ROUND(
        100 * SUM(
            CASE
                WHEN delivery.order_status = 'delivered'
                 AND delivery.order_delivered_customer_date IS NOT NULL
                 AND delivery.order_estimated_delivery_date IS NOT NULL
                 AND delivery.order_delivered_customer_date >
                     delivery.order_estimated_delivery_date
                    THEN 1
                ELSE 0
            END
        ) / NULLIF(
            SUM(
                CASE
                    WHEN delivery.order_status = 'delivered'
                     AND delivery.order_delivered_customer_date IS NOT NULL
                     AND delivery.order_estimated_delivery_date IS NOT NULL
                        THEN 1
                    ELSE 0
                END
            ),
            0
        ),
        2
    ) AS late_delivery_rate_percent,
    ROUND(reviews.average_review_score, 2) AS average_review_score,
    reviews.low_score_reviews,
    reviews.reviews
FROM seller_delivery AS delivery
LEFT JOIN seller_reviews AS reviews
    ON reviews.seller_id = delivery.seller_id
GROUP BY
    delivery.seller_id,
    reviews.average_review_score,
    reviews.low_score_reviews,
    reviews.reviews
ORDER BY late_delivery_rate_percent DESC, seller_orders DESC;
