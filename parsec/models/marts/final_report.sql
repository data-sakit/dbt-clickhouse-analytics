{{ config(materialized='table') }}

WITH base_data AS (
    SELECT 
        o.order_date,
        o.order_month,
        o.order_year,
        c.customer_name,
        c.customer_city,
        p.product_name,
        cat.category_name,
        od.unit_price,
        od.quantity,
        od.discount,
        o.freight
    FROM {{ ref('base_orders') }} o
    JOIN {{ ref('base_order_details') }} od ON o.order_id = od.order_id
    JOIN {{ ref('base_customers') }} c ON o.customer_id = c.customer_id
    JOIN {{ ref('base_products') }} p ON od.product_id = p.product_id
    JOIN {{ ref('base_categories') }} cat ON p.category_id = cat.category_id
),

transformed_data AS (
    SELECT 
        *,
        (unit_price * quantity) AS gross_revenue,
        ((unit_price * quantity) * (1 - discount)) AS net_revenue,
        (net_revenue * 0.20) AS tax_amount,
        upper(customer_city) AS city_upper,
        
        -- 1. Аналог unit_net_profit: используем if для защиты от деления на 0
        net_revenue / if((gross_revenue / net_revenue) = 0, 1, (gross_revenue / net_revenue)) AS unit_net_profit,
        
        -- 2. Считаем среднее по всей таблице (аналог df.mean())
        avg(gross_revenue) OVER () AS avg_gross_total
    FROM base_data
),

final_union AS (
    -- 1. Основные данные (COMPLETED)
    SELECT 
        order_date,
        order_month,
        order_year,
        customer_name,
        city_upper,
        product_name,
        category_name,
        gross_revenue,
        net_revenue,
        tax_amount,
        unit_net_profit,
        -- Аналог order_segment: High/Low
        if(gross_revenue > avg_gross_total, 'High', 'Low') AS order_segment,
        'COMPLETED' AS status
    FROM transformed_data

    UNION ALL

    -- 2. Логика REJECTED
    SELECT 
        order_date,
        order_month,
        order_year,
        'REJECTED: ' || customer_name AS customer_name,
        city_upper,
        product_name,
        category_name,
        gross_revenue * -1 AS gross_revenue,
        net_revenue * -1 AS net_revenue,
        tax_amount * -1 AS tax_amount,
        unit_net_profit * -1 AS unit_net_profit,
        if(gross_revenue > avg_gross_total, 'High', 'Low') AS order_segment,
        'REJECTED' AS status
    FROM transformed_data
    WHERE freight > 100
)

SELECT * FROM final_union