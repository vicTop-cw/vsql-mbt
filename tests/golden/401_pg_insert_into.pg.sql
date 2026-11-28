INSERT INTO TABLE dwd.orders_daily (id, name, dt)
SELECT id, name, '2026-11-28' FROM ods.orders WHERE dt = '2026-11-28';
