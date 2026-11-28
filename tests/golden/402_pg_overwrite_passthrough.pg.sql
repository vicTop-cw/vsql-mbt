INSERT OVERWRITE TABLE dwd.orders_daily PARTITION (dt='2026-11-28')
SELECT id, name FROM ods.orders WHERE dt = '2026-11-28';
