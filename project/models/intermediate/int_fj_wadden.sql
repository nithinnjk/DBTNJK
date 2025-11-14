WITH fj_wadden AS (
    select * 
    from {{ ref('src_fj_wadden') }}
),

distributor_accts AS (
    select * 
    from {{ ref('src_distributor_accts') }}
),

updated_pch AS (
    select
        fw.product_description,
        fw.distribution_description,
        fw.item_id,
        fw.vendor_name,
        fw.customer_id,
        fw.customer_name,
        fw.invoice_id,
        fw.gtin,
        fw.quantity_shipped,
        fw.invoiced_amount,
        fw.invoice_date,
        case
            when da.distributor_code like 'FJW' then da.store_id
            when fw.customer_id::text like '340992' then '4430'
            else null
        end as pch_code

    from fj_wadden fw
    left join distributor_accts da
        on da.customer_id = fw.customer_id::text
)

select *
from updated_pch
