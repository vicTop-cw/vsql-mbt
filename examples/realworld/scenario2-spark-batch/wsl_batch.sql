-- 场景2 WSL Spark 跑批脚本(验证"启动即可运行")
-- 输入: scenario2 渲染后 SQL(--date 20261210 渲染, run_date 引用绑定输出基准日)
-- 流程: 建库 → 建源表/目标表 → 插源数据 → 跑渲染 SQL → 验证产出

-- 建库(ods/dwd/dws/dwh 数仓分层, 实战暴露: 库未建致 TABLE_OR_VIEW_NOT_FOUND)
CREATE DATABASE IF NOT EXISTS ods;
CREATE DATABASE IF NOT EXISTS dwd;
CREATE DATABASE IF NOT EXISTS dws;
CREATE DATABASE IF NOT EXISTS dwh;

-- 源表(ods.orders_stg, 模拟上游落地)
CREATE TABLE IF NOT EXISTS ods.orders_stg (order_id INT, customer_id INT, total_amount DECIMAL(18,4), dt STRING);
INSERT INTO ods.orders_stg VALUES (101, 1, 99.50, '20261210'), (102, 1, 50.25, '20261210'), (103, 2, 20.00, '20261210');

-- 目标表(dwd/dws/dwh, 模拟数仓分层)
CREATE TABLE IF NOT EXISTS dwd.orders_daily (order_id INT, customer_id INT, total_amount DECIMAL(18,4), dt STRING);
CREATE TABLE IF NOT EXISTS dws.customer_daily (customer_id INT, day_amount DECIMAL(18,4), order_count INT, dt STRING);
CREATE TABLE IF NOT EXISTS dwh.quality_daily (check_date STRING, checked_rows INT, dt STRING);

-- 跑批(渲染后 SQL, dt='20261210' 已固化)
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

-- 验证产出(期望: dwd 3 行, dws 2 客户, dwh 1 检查行)
SELECT 'dwd_rows' AS chk, COUNT(*) AS n FROM dwd.orders_daily WHERE dt='20261210';
SELECT 'dws_rows' AS chk, COUNT(*) AS n FROM dws.customer_daily WHERE dt='20261210';
SELECT 'dwh_rows' AS chk, COUNT(*) AS n FROM dwh.quality_daily WHERE dt='20261210';
SELECT 'dws_amount' AS chk, SUM(day_amount) AS n FROM dws.customer_daily WHERE dt='20261210';
