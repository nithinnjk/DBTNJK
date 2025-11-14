with nuquest as (
    select *
    from {{ ref('src_nuquest') }}
),


distributor_accts as (
    select *
    from {{ ref('src_distributor_accts') }}
),

molecule_list as (
    select *
    from {{ ref('src_molecule_list') }}
),

transformed as (

    select
        n.province,
        n.customer_id,

        case
            when da.distributor_code like 'NUQ' then da.store_id
            else null
        end as pch_number,

        n.customer_name,
        n.sales_date,
        n.item_id,
        n.din,
        n.item_description,
        n.gtin,
        n.vendor_name,
        n.quantity_shipped,
        n.amount_invoiced,

        coalesce(
            cml.draw_rate,
            case
                when regexp_replace(ltrim(n.gtin::text, '0'), ' ', '', 'g') = '106973590003208' then 0.09
                when regexp_replace(ltrim(n.gtin::text, '0'), ' ', '', 'g') = '107540178000059' then 0.55
                when regexp_replace(ltrim(n.gtin::text, '0'), ' ', '', 'g') = '57513188880' then 0.59
                when regexp_replace(ltrim(n.gtin::text, '0'), ' ', '', 'g') = '5753213625' then 0.65
                else null
            end
        ) as draw_rate,

        coalesce(
            cml.rec_rate,
            case
                when regexp_replace(ltrim(n.gtin::text, '0'), ' ', '', 'g') = '106973590003208' then 0.10
                when regexp_replace(ltrim(n.gtin::text, '0'), ' ', '', 'g') = '107540178000059' then 0.56
                when regexp_replace(ltrim(n.gtin::text, '0'), ' ', '', 'g') = '57513188880' then 0.60
                when regexp_replace(ltrim(n.gtin::text, '0'), ' ', '', 'g') = '5753213625' then 0.66
                else null
            end
        ) as rec_rate

    from nuquest n
    left join distributor_accts da
        on da.customer_id = n.customer_id
    left join molecule_list cml
        on regexp_replace(ltrim(n.gtin::text, '0'), ' ', '', 'g') = trim(leading '0' from cml.gtin_no_zeros)::text
)

select *
from transformed