select
    year,
    months,
    round(sum(gross_amount_usd), 2) as total_gross_usd,
    round(sum(net_amount_usd), 2) as total_net_usd,
    round(sum(gross_amount_usd - net_amount_usd), 2) as discount_given_usd,
    round(avg(discount_pct), 2) as avg_discount_pct
from {{ ref('silver_dim_orders_customers') }}
group by year, months