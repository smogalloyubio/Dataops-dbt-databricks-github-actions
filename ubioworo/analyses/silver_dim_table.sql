select
 distinct day_name
from {{ ref('silver_dim_orders_customers') }}