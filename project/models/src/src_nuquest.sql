with source as (

    select * 
    from {{ source('raw_tables', 'raw_nuquest') }}

),

cleaned as (

    select
        -- location and customer
        upper(trim({{ safe_null('"Prov"') }})) as province,
        {{ safe_null('"Customer#"') }} as customer_id,
        upper(trim({{ safe_null('"Bill To Name"') }})) as customer_name,
        cast({{ safe_null('"Invoice Date"') }} as date) as sales_date,
        {{ safe_null('"Item Code"') }} as item_id,
        cast({{ safe_null('"DIN"') }} as integer) as din,
        trim({{ safe_null('"Item Code Description"') }}) as item_description,
        lpad(
            to_char(
                regexp_replace({{ safe_null('"UPC"') }}, '[^0-9]', '', 'g')::numeric,
                'FM9999999999999999990'
            )::text,
            14,
            '0'
        ) as gtin,
        trim({{ safe_null('"Vendor Name"') }}) as vendor_name,
        cast({{ safe_null('"Qty"') }} as integer) as quantity_shipped,
        cast({{ safe_null('"Ext Price"') }} as numeric) as amount_invoiced

    from source


),

deduplicated as (

    select distinct *
    from cleaned

)

select *
from deduplicated