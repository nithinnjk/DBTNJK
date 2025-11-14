with source as (

    select * from {{ ref('int_fj_wadden') }}

),

transformed as (

    select
    
        invoice_id,
        i.item_id,
        c.customer_id,
        s.invoice_date,
        s.quantity_shipped,
        s.invoiced_amount

    from source s
    left join {{ ref('dim_fjw_customer') }} c
    on s.customer_id = c.customer_id
    left join {{ ref('dim_fjw_product_and_vendor') }} i
    on s.item_id = i.item_id
),

deduplicated as (

    select distinct *
    from transformed

)

select *
from deduplicated