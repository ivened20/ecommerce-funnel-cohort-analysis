
-- Конверсия и выручка по брендам.
-- Пустые и NULL-значения объединяются в группу «не указан».
WITH ev AS (
    SELECT
        user_id,
        event_type,
        event_time,
        price,
        COALESCE(NULLIF(TRIM(brand), ''), 'не указан') AS brand
    FROM events_clean
    WHERE event_type IN ('view', 'purchase')
),
v AS (
    SELECT
        user_id,
        brand,
        MIN(event_time) AS first_view
    FROM ev
    WHERE event_type = 'view'
    GROUP BY 1, 2
),
p AS (
    SELECT
        user_id,
        brand,
        MAX(event_time) AS last_purchase,
        SUM(price) FILTER (WHERE price > 0) AS revenue
    FROM ev
    WHERE event_type = 'purchase'
    GROUP BY 1, 2
)
SELECT
    COALESCE(v.brand, p.brand) AS brand,
    COUNT(v.user_id) AS viewers,
    COUNT(*) FILTER (
        WHERE v.first_view IS NOT NULL
          AND p.last_purchase >= v.first_view
    ) AS viewer_buyers,
    COUNT(p.user_id) AS buyers_all,
    SUM(p.revenue) AS revenue
FROM v
FULL OUTER JOIN p
    ON v.user_id = p.user_id
   AND v.brand = p.brand
GROUP BY 1;
