with dim_imp_customer as (

    select * from {{ ref('dim_imp_customer') }}

),

dim_imp_product as (

    select * from {{ ref('dim_imp_product') }}

),

dim_imp_vendor as (

    select * from {{ ref('dim_imp_vendor') }}

),

fct_imp_sales as (

    select * from {{ ref('fct_imp_sales') }}

),

combined as (

    select
        f.sales_id,
        c.customer_id,
        p.item_id,
        v.vendor_id,
        c.customer_name,
        c.pch_number,
        c.province_code,
        p.item_description,
        p.din,
        p.item_class_code,
        p.gtin,
        v.vendor_name,
        f.quantity_shipped,
        f.amount_less_upcharge,
        f.amount_with_upcharge,
        f.draw_rate,
        f.rec_rate,
        f.invoice_date
    from fct_imp_sales as f
        left join dim_imp_customer as c
    on f.customer_id = c.customer_id
        left join dim_imp_product as p
    on f.item_id = p.item_id
        left join dim_imp_vendor as v
    on f.vendor_id = v.vendor_id
)

select *
from combined