select
    year,
    months,
    day_name,
    count(*) as line_items,
    round(sum(net_amount_usd), 2) as total_net_usd,
    round(avg(net_amount_usd), 2) as avg_net_usd
from {{ ref('silver_dim_orders_customers') }}
group by year, months, day_name
order by total_net_usd desc, avg_net_usd desc