WITH active AS (
  SELECT id FROM ods.orders WHERE dt = '2026-11-28'
)
SELECT * FROM active;
