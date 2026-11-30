USE ecommerce_analysis;

WITH product_sales AS (
    SELECT
        i.product_id,
        COUNT(DISTINCT i.order_id) AS orders,
        COUNT(*) AS units_sold,
        SUM(i.price) AS revenue,
        AVG(i.price) AS average_price,
        AVG(i.freight_value) AS average_freight
    FROM items AS i
    GROUP BY i.product_id
)
SELECT
    p.product_category_name,
    COALESCE(t.product_category_name_english, p.product_category_name)
        AS category_name,
    COUNT(DISTINCT p.product_id) AS catalog_products,
    SUM(COALESCE(s.units_sold, 0)) AS units_sold,
    ROUND(SUM(COALESCE(s.revenue, 0)), 2) AS revenue,
    ROUND(AVG(s.average_price), 2) AS average_product_price,
    ROUND(AVG(s.average_freight), 2) AS average_freight,
    ROUND(
        100 * SUM(COALESCE(s.revenue, 0))
        / NULLIF(SUM(SUM(COALESCE(s.revenue, 0))) OVER (), 0),
        2
    ) AS revenue_share_percent
FROM products AS p
LEFT JOIN product_category_name_translation AS t
    ON t.product_category_name = p.product_category_name
LEFT JOIN product_sales AS s
    ON s.product_id = p.product_id
GROUP BY p.product_category_name, t.product_category_name_english
ORDER BY revenue DESC;

SELECT
    p.product_id,
    p.product_category_name,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm,
    p.product_length_cm * p.product_height_cm * p.product_width_cm
        AS product_volume_cm3,
    ROUND(
        p.product_weight_g
        / NULLIF(p.product_length_cm * p.product_height_cm * p.product_width_cm, 0),
        5
    ) AS weight_density_g_per_cm3
FROM products AS p
LEFT JOIN items AS i
    ON i.product_id = p.product_id
WHERE i.order_id IS NULL
ORDER BY p.product_category_name, p.product_id;

SELECT
    p.product_id,
    p.product_category_name,
    p.product_weight_g,
    p.product_length_cm * p.product_height_cm * p.product_width_cm
        AS product_volume_cm3,
    ROUND(AVG(i.freight_value), 2) AS average_freight_value,
    ROUND(AVG(i.price), 2) AS average_item_price
FROM products AS p
JOIN items AS i
    ON i.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_category_name,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm
ORDER BY average_freight_value DESC;
