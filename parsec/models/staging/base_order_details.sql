SELECT
    "orderID" AS order_id,
    "productID" AS product_id,
    "unitPrice" AS unit_price,
    quantity,
    discount
FROM {{ source('clickhouse_raw', 'stg_order_details') }}