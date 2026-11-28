SELECT a.id, b.name
FROM dwd.orders_daily a
JOIN dim.users b ON a.user_id = b.id
WHERE a.dt = '2026-11-28';
