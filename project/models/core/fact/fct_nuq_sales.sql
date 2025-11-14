with source as (

    select * from {{ ref('int_nuquest') }}

),

transformed as (

    select
        {{ dbt_utils.generate_surrogate_key(['i.item_id', 'c.customer_id', 's.sales_date']) }} as sales_id,
        c.customer_id,
        i.item_id,
        s.sales_date,
        s.quantity_shipped,
        s.amount_invoiced,
        s.draw_rate,
        s.rec_rate
    from source s
    left join {{ ref('dim_nuq_customer') }} c
    on s.customer_id = c.customer_id
    left join {{ ref('dim_nuq_product_and_vendor') }} i
    on s.item_id = i.item_id

),

deduplicated as (

    select distinct *
    from transformed

)

select *
from deduplicated