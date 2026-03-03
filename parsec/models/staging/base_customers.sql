SELECT
    "customerID" AS customer_id,
    "companyName" AS customer_name,
    city AS customer_city
FROM {{ source('clickhouse_raw', 'stg_customers') }}
