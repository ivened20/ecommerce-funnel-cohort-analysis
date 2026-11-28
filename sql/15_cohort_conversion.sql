-- Конверсия пользователей с ФИКСИРОВАННЫМ окном {window_days} дн. от первого просмотра, по неделям первого просмотра.
-- В расчёт входят только пользователи, у которых окно целиком укладывается в данные
-- (first_view + окно <= последнее событие), поэтому поздние пользователи не занижают результат.
-- Покупка засчитывается, если она в интервале [first_view, first_view + окно).
-- Параметр {window_days} подставляется из ноутбука.
WITH bounds AS (SELECT MAX(event_time) AS max_t FROM events_clean),
fv AS (
    SELECT user_id, MIN(event_time) AS first_view
    FROM events_clean
    WHERE event_type = 'view'
    GROUP BY 1
),
pur AS (
    SELECT user_id, event_time FROM events_clean WHERE event_type = 'purchase'
),
conv AS (
    SELECT fv.user_id, fv.first_view, COUNT(pur.user_id) > 0 AS converted
    FROM fv
    LEFT JOIN pur
      ON pur.user_id = fv.user_id
     AND pur.event_time >= fv.first_view
     AND pur.event_time <  fv.first_view + INTERVAL '{window_days} days'
    GROUP BY 1, 2
)
SELECT date_diff('day', DATE '2019-10-01', first_view::DATE) // 7 AS first_view_week,
       COUNT(*)                         AS eligible_viewers,
       COUNT(*) FILTER (WHERE converted) AS converted_viewers
FROM conv, bounds
WHERE first_view + INTERVAL '{window_days} days' <= bounds.max_t
GROUP BY 1
ORDER BY 1
