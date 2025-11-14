with source as (

    select *
    from {{ source('raw_tables', 'raw_mckesson') }}

),

split_data as (

    select
        split_part("Data", '|', 1)  as dc,
        split_part("Data", '|', 2)  as prov,
        split_part("Data", '|', 3)  as customer,
        split_part("Data", '|', 4)  as name,
        split_part("Data", '|', 5)::integer  as date,
        split_part("Data", '|', 6)  as item,
        split_part("Data", '|', 7)  as descript,
        split_part("Data", '|', 8)  as gtin,
        split_part("Data", '|', 9)  as vnd_code,
        split_part("Data", '|', 10) as vnd_number,
        split_part("Data", '|', 11) as vnd_name,
        split_part("Data", '|', 12) as class,
        split_part("Data", '|', 13) as ordered,
        split_part("Data", '|', 14) as shipped,
        split_part("Data", '|', 15) as price,
        split_part("Data", '|', 16) as billback,
        split_part("Data", '|', 17) as subsidy,
        split_part("Data", '|', 18) as sic,
        split_part("Data", '|', 19) as promo,
        split_part("Data", '|', 20) as special,
        split_part("Data", '|', 21) as nwda,
        split_part("Data", '|', 22) as din
    from source

),

cleaned as (

    select
        -- location + customer
        upper(trim({{ safe_null('prov') }})) as province,
        {{ safe_null('customer') }}::integer as customer_id,
        upper(trim({{ safe_null('name') }})) as customer_name,

        -- date
        to_date({{ safe_null('date') }}::text, 'YYYYMMDD') as sales_date,

        -- item details
        {{ safe_null('item') }}::integer as item_id,
        trim({{ safe_null('descript') }}) as item_description,
        cast({{ safe_null('din') }} as integer) as din,

        -- GTIN standardized
        lpad(
            to_char(
                regexp_replace({{ safe_null('gtin') }}, '[^0-9]', '', 'g')::numeric,
                'FM9999999999999999990'
            )::text,
            14,
            '0'
        ) as gtin,

        -- vendor details
        trim({{ safe_null('vnd_name') }}) as vendor_name,
        trim({{ safe_null('vnd_code') }}) as vendor_code,
        {{ safe_null('vnd_number') }}::integer as vendor_number,

        -- class
        {{ safe_null('class') }} as item_class,

        -- ordered & shipped quantities
        cast({{ safe_null('ordered') }} as integer) as quantity_ordered,
        cast({{ safe_null('shipped') }} as integer) as quantity_shipped,

        -- price & financials
        cast({{ safe_null('price') }} as numeric) as price,
        cast({{ safe_null('billback') }} as numeric) as billback_amount,
        cast({{ safe_null('subsidy') }} as numeric) as subsidy_amount,
        cast({{ safe_null('sic') }} as numeric) as sic_amount,
        cast({{ safe_null('promo') }} as numeric) as promo_amount,

        trim({{ safe_null('special') }}) as special_flag,
        trim({{ safe_null('nwda') }})::integer as nwda_code

    from split_data

),

deduplicated as (

    select distinct *
    from cleaned

)

select *
from deduplicated
