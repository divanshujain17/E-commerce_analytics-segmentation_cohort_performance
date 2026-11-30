USE ecommerce_analysis;

WITH payment_totals AS (
    SELECT
        payment_type,
        COUNT(*) AS payment_records,
        COUNT(DISTINCT order_id) AS orders,
        SUM(payment_value) AS payment_value
    FROM payments
    GROUP BY payment_type
)
SELECT
    payment_type,
    payment_records,
    orders,
    ROUND(payment_value, 2) AS payment_value,
    ROUND(
        100 * payment_value / NULLIF(SUM(payment_value) OVER (), 0),
        2
    ) AS payment_value_share_percent
FROM payment_totals
ORDER BY payment_value DESC;

WITH order_baskets AS (
    SELECT
        order_id,
        SUM(price) AS basket_value
    FROM items
    GROUP BY order_id
),
order_payment_terms AS (
    SELECT
        order_id,
        MAX(payment_installments) AS installment_count,
        SUM(payment_value) AS paid_value
    FROM payments
    GROUP BY order_id
)
SELECT
    CASE
        WHEN terms.installment_count = 1 THEN '1'
        WHEN terms.installment_count BETWEEN 2 AND 3 THEN '2-3'
        WHEN terms.installment_count BETWEEN 4 AND 6 THEN '4-6'
        WHEN terms.installment_count BETWEEN 7 AND 12 THEN '7-12'
        ELSE '13+'
    END AS installment_bucket,
    COUNT(*) AS orders,
    ROUND(AVG(baskets.basket_value), 2) AS average_basket_value,
    ROUND(AVG(terms.paid_value), 2) AS average_payment_value
FROM order_payment_terms AS terms
JOIN order_baskets AS baskets
    ON baskets.order_id = terms.order_id
GROUP BY installment_bucket
ORDER BY MIN(terms.installment_count);

WITH item_totals AS (
    SELECT order_id, SUM(price) AS item_value
    FROM items
    GROUP BY order_id
),
payment_totals AS (
    SELECT order_id, SUM(payment_value) AS payment_value
    FROM payments
    GROUP BY order_id
)
SELECT
    COALESCE(items.order_id, payments.order_id) AS order_id,
    ROUND(COALESCE(items.item_value, 0), 2) AS item_value,
    ROUND(COALESCE(payments.payment_value, 0), 2) AS payment_value,
    ROUND(
        COALESCE(payments.payment_value, 0) - COALESCE(items.item_value, 0),
        2
    ) AS payment_minus_item_value
FROM item_totals AS items
LEFT JOIN payment_totals AS payments
    ON payments.order_id = items.order_id
WHERE ABS(COALESCE(payments.payment_value, 0) - COALESCE(items.item_value, 0)) > 0.01
UNION ALL
SELECT
    payments.order_id,
    0 AS item_value,
    ROUND(payments.payment_value, 2) AS payment_value,
    ROUND(payments.payment_value, 2) AS payment_minus_item_value
FROM payment_totals AS payments
LEFT JOIN item_totals AS items
    ON items.order_id = payments.order_id
WHERE items.order_id IS NULL;
