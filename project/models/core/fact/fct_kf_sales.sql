with source as (

    select * from {{ ref('int_kohl_and_frisch') }}

),

transformed as (

    select
        {{ dbt_utils.generate_surrogate_key(['v.vendor_id', 'p.item_id', 'c.store_id', 's.sales_date_from']) }} as sales_id,
        v.vendor_id,
        p.item_id,
        c.store_id,
        s.sales_date_from,
        s.quantity,
        s.total_value,
        s.draw_rate,
        s.rec_rate,
        s.k_and_f_qualified,
        s.k_and_f_rebate,
        s.compliance_flag
    from source s
    left join {{ ref('dim_kf_customer') }} as c
    on s.store_id = c.store_id
    left join {{ ref('dim_kf_product') }} as p
    on s.item_id = p.item_id
    left join {{ ref('dim_kf_vendor') }} as v
    on s.vendor_id = v.vendor_id

),

deduplicated as (

    select distinct *
    from transformed

)

select *
from deduplicated