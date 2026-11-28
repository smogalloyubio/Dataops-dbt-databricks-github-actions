with dim_order_customer as (

    select
        order_id,
        order_date,
        updated_at as order_updated_at,
        customer_id,
        product_id,
        location_id,
        quantity,
        unit_price_usd,
        discount_pct,
        gross_amount_usd,
        net_amount_usd
    from {{ ref('bronze_dim_orders') }}

),

customer_table as (

    select
        customer_id,
        first_name,
        last_name,
        customer_email,
        customer_tier,
        updated_at as customer_updated_at
    from {{ ref('bronze_dim_customers') }}

),

product_table as (

    select
        product_id,
        product_name,
        product_category,
        unit_price_usd as product_unit_price_usd,
        updated_at as product_updated_at
    from {{ ref('bronze_dim_products') }}

)

select
    o.order_id,
    o.order_date,
    o.customer_id,
    p.product_id,
    o.location_id,
    o.quantity,
    o.unit_price_usd,
    o.discount_pct,
    o.gross_amount_usd,
    o.net_amount_usd,
    monthname(o.order_date) as months,
    dayname(o.order_date) as day_name,
    year(o.order_date) as year,
    (o.quantity * o.unit_price_usd) as total_revenue,
    p.product_name,
    p.product_category,
    c.first_name,
    c.last_name
from dim_order_customer as o
inner join customer_table as c
    on o.customer_id = c.customer_id
inner join product_table as p
    on o.product_id = p.product_id