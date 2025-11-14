with source as (

    select * from {{ ref('int_imperial') }}

),

transformed as (

    select
        {{ dbt_utils.generate_surrogate_key(['p.item_id', 'v.vendor_id', 'c.customer_id', 's.invoice_date']) }} as sales_id,
        p.item_id,
        v.vendor_id,
        c.customer_id,
        s.quantity_shipped,
        s.amount_less_upcharge,
        s.amount_with_upcharge,
        s.draw_rate, 
        s.rec_rate,
        s.invoice_date
    from source s
    left join {{ ref('dim_imp_customer') }} as c
    on s.customer_id = c.customer_id
    left join {{ ref('dim_imp_product') }} as p
    on s.item_id = p.item_id
    left join {{ ref('dim_imp_vendor') }} as v
    on s.vendor_id = v.vendor_id

),

deduplicated as (

    select distinct *
    from transformed

)

select *
from deduplicated