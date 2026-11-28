with source_customers as (

    select *
    from {{ source('source', 'raw_customers') }}

),

cleaned as (

    select
        customer_id,
        trim(customer_name) as full_name,
        split(trim(customer_name), '\\s+') as name_parts,
        customer_email,
        customer_tier,
        updated_at
    from source_customers

)

select
    customer_id,
    nullif(element_at(name_parts, 1), '') as first_name,
    case
        when size(name_parts) > 1
            then nullif(element_at(name_parts, -1), '')
        else null
    end as last_name,
    lower(customer_email) as customer_email,
    initcap(customer_tier) as customer_tier,
    updated_at
from cleaned