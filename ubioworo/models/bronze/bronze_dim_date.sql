with cte_table as (

    select *
    from {{ source('source', 'raw_dates') }}

)

select
    date_id,
    order_date,
    year,
    case
        when quarter = 1 then 'first_quarter'
        when quarter = 2 then 'second_quarter'
        when quarter = 3 then 'third_quarter'
        else 'fourth_quarter'
    end as quarter_label,
    month,
    month_name,
    day_of_month,
    day_name,
    is_weekend
from cte_table