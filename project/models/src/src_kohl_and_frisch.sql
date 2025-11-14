with source as (

    select * 
    from {{ source('raw_tables', 'raw_kohl_and_frisch') }}

),

cleaned as (

    select

        cast({{ safe_null('"Period From"') }} as date) as sales_date_from,
        trim({{ safe_null('"Vendor"') }}) as vendor_name,
        {{ safe_null('"Store #"') }}                           as store_id,
        trim({{ safe_null('"Store Name"') }})                    as store_name,
        trim({{ safe_null('"Province"') }})                as store_province,
        cast({{ safe_null('"Item #"') }} as integer)           as item_id,
        trim({{ safe_null('"Item Description"') }})              as item_description,
        trim({{ safe_null('"Item Group Minor"') }})              as item_group_minor,
        trim({{ safe_null('"Item Type"') }})                     as item_type,
        trim({{ safe_null('"B/G Flag"') }})             as brand_generic_flag,
        cast({{ safe_null('"DIN"') }} as bigint)                   as din,
        lpad(
            to_char(
                regexp_replace({{ safe_null('"UPC"') }}, '[^0-9]', '', 'g')::numeric,
                'FM9999999999999999990'
            )::text,
            14,
            '0'
        )                                 as upc,
        cast({{ safe_null('"Quantity"') }} as integer)                  as quantity,
        cast({{ safe_null('"Value"') }} as numeric(18,2))          as total_value

    from source
)
, deduplicated as (

    select distinct *
    from cleaned
)

select *
from deduplicated
