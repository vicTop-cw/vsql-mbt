DELETE FROM dwd.orders_daily WHERE dt='2026-11-28';
INSERT INTO dwd.orders_daily SELECT id, name FROM ods.orders WHERE dt = '2026-11-28';
