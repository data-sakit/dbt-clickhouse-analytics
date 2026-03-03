SELECT
    "categoryID" AS category_id,
    "categoryName" AS category_name
FROM {{ source('clickhouse_raw', 'stg_categories') }}
