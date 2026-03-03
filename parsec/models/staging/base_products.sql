SELECT
    "productID" AS product_id,
    "productName" AS product_name,
    "categoryID" AS category_id
FROM {{ source('clickhouse_raw', 'stg_products') }}
