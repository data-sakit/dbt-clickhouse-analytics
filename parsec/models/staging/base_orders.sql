SELECT
    "orderID" AS order_id,
    "customerID" AS customer_id,
    "employeeID" AS employee_id,
    "orderDate" AS order_date,
    -- Добавляем логику трансформации из твоего скрипта
    toMonth(order_date) AS order_month,
    toYear(order_date) AS order_year,
    freight
FROM {{ source('clickhouse_raw', 'stg_orders') }}