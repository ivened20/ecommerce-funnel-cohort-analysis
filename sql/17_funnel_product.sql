-- Конверсия на уровне ТОВАРА: пользователь посмотрел product_id и купил этот же product_id не раньше первого просмотра.
-- Сравнивается с категорийной конверсией: разрыв показывает, как часто люди покупают не то, что смотрели.
WITH v AS (
    SELECT user_id, product_id, MIN(event_time) AS first_view
    FROM events_clean
    WHERE event_type = 'view' AND product_id IS NOT NULL
    GROUP BY 1, 2
),
p AS (
    SELECT user_id, product_id, MAX(event_time) AS last_purchase
    FROM events_clean
    WHERE event_type = 'purchase' AND product_id IS NOT NULL
    GROUP BY 1, 2
)
SELECT COUNT(*)                                                                    AS viewer_product_pairs,
       COUNT(*) FILTER (WHERE p.last_purchase >= v.first_view)                     AS pairs_bought,
       COUNT(DISTINCT v.user_id)                                                   AS viewers,
       COUNT(DISTINCT v.user_id) FILTER (WHERE p.last_purchase >= v.first_view)    AS users_bought_viewed_product
FROM v LEFT JOIN p ON v.user_id = p.user_id AND v.product_id = p.product_id
