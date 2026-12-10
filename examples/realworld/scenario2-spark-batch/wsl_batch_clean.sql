CREATE DATABASE IF NOT EXISTS ods;
CREATE DATABASE IF NOT EXISTS dwd;
CREATE DATABASE IF NOT EXISTS dws;
CREATE DATABASE IF NOT EXISTS dwh;
CREATE TABLE IF NOT EXISTS ods.orders_stg (order_id INT, customer_id INT, total_amount DECIMAL(18,4)) PARTITIONED BY (dt STRING);
INSERT INTO ods.orders_stg PARTITION (dt='20261210') VALUES (101, 1, 99.50), (102, 1, 50.25), (103, 2, 20.00);
CREATE TABLE IF NOT EXISTS dwd.orders_daily (order_id INT, customer_id INT, total_amount DECIMAL(18,4)) PARTITIONED BY (dt STRING);
CREATE TABLE IF NOT EXISTS dws.customer_daily (customer_id INT, day_amount DECIMAL(18,4), order_count INT) PARTITIONED BY (dt STRING);
CREATE TABLE IF NOT EXISTS dwh.quality_daily (check_date STRING, checked_rows INT) PARTITIONED BY (dt STRING);
INSERT OVERWRITE TABLE dwd.orders_daily PARTITION (dt='20261210')
SELECT order_id, customer_id, total_amount
FROM ods.orders_stg
WHERE dt = '20261210';
INSERT OVERWRITE TABLE dws.customer_daily PARTITION (dt='20261210')
SELECT customer_id, SUM(total_amount) AS day_amount, COUNT(*) AS order_count
FROM dwd.orders_daily
WHERE dt = '20261210'
GROUP BY customer_id;
INSERT OVERWRITE TABLE dwh.quality_daily PARTITION (dt='20261210')
SELECT '20261210' AS check_date, COUNT(*) AS checked_rows
FROM dws.customer_daily
WHERE dt = '20261210';
SELECT 'dwd_rows' AS chk, COUNT(*) AS n FROM dwd.orders_daily WHERE dt='20261210';
SELECT 'dws_rows' AS chk, COUNT(*) AS n FROM dws.customer_daily WHERE dt='20261210';
SELECT 'dwh_rows' AS chk, COUNT(*) AS n FROM dwh.quality_daily WHERE dt='20261210';
SELECT 'dws_amount' AS chk, SUM(day_amount) AS n FROM dws.customer_daily WHERE dt='20261210';
