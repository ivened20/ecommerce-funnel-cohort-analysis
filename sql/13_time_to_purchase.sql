-- Сколько проходит от первого просмотра до первой покупки (только для купивших после просмотра).
-- Первая покупка берётся СРЕДИ ПОКУПОК ПОСЛЕ первого просмотра. Раньше брался MIN(purchase) вообще,
-- и пользователь, купивший до первого просмотра и ещё раз после, выпадал из выборки (в отличие от 06_funnel_users).
-- Ограничение: у тех, кто впервые появился в конце месяца, окно наблюдения короче,
-- поэтому быстрые покупки в этой выборке видны лучше, чем долгие.
WITH fv AS (
    SELECT user_id, MIN(event_time) AS first_view
    FROM events_clean
    WHERE event_type = 'view'
    GROUP BY 1
),
fp AS (
    SELECT fv.user_id, fv.first_view, MIN(e.event_time) AS first_purchase
    FROM fv
    JOIN events_clean e
      ON e.user_id = fv.user_id
     AND e.event_type = 'purchase'
     AND e.event_time >= fv.first_view
    GROUP BY 1, 2
)
SELECT CASE WHEN date_diff('minute', first_view, first_purchase) < 60    THEN '1: до 1 часа'
            WHEN date_diff('minute', first_view, first_purchase) < 1440  THEN '2: 1–24 часа'
            WHEN date_diff('minute', first_view, first_purchase) < 10080 THEN '3: 1–7 дней'
            ELSE                                                              '4: больше 7 дней' END AS time_to_purchase,
       COUNT(*) AS buyers
FROM fp
GROUP BY 1
ORDER BY 1
