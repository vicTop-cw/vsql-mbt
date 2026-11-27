INSERT OVERWRITE TABLE ${schema}.order_items_stg PARTITION (dt='${dt}')
SELECT item_id, order_id, qty
FROM ods.items_raw
WHERE dt = '${dt}'
