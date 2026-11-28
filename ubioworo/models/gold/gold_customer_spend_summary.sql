select
    first_name,
    last_name,
    count(*) as total_orders_or_lines,
    count_if(discount_pct > 0) as discounted_lines,
    round(sum(gross_amount_usd), 2) as total_gross_usd,
    round(sum(net_amount_usd), 2) as total_net_usd
from {{ ref('silver_dim_orders_customers') }}
group by first_name, last_name