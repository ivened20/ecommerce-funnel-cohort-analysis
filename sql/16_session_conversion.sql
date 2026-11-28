-- Сессионная конверсия, основной KPI.
-- sessions_all: все сессии, в которых есть хоть одно событие (view/cart/purchase). Это не все сессии сайта:
--   главной, поиска и каталога в данных нет, поэтому знаменатель всё равно «сессии с товарным событием».
-- sessions_with_view: сессии с просмотром товара (старый знаменатель).
-- sessions_with_purchase: сессии, где была хотя бы одна покупка (приближение к числу заказов).
-- Для сессий с cart/purchase без view покупка засчитывается в sessions_all, но не в view-конверсию.
WITH s AS (
    SELECT user_session,
           MIN(event_time) FILTER (WHERE event_type = 'view')     AS first_view,
           MAX(event_time) FILTER (WHERE event_type = 'purchase') AS last_purchase
    FROM events_clean
    GROUP BY 1
)
SELECT COUNT(*)                                                                  AS sessions_all,
       COUNT(first_view)                                                         AS sessions_with_view,
       COUNT(last_purchase)                                                      AS sessions_with_purchase,
       COUNT(*) FILTER (WHERE first_view IS NOT NULL AND last_purchase >= first_view) AS sessions_view_purchase
FROM s
