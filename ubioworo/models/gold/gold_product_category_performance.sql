select
    product_category,
    product_name,
    count(*) as line_items,
    round(sum(gross_amount_usd), 2) as total_gross_usd,
    round(sum(net_amount_usd), 2) as total_net_usd,
    round(sum(total_revenue), 2) as sum_total_revenue
from {{ ref('silver_dim_orders_customers') }}
group by product_category, product_name