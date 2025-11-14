with source as (

    select * 
    from {{ source('raw_tables', 'raw_imperial') }}
    
),

cleaned as (

    select
        -- date normalization
        cast({{ safe_null('"Posting Date"') }} as date) as invoice_date,

        -- vendor details
        trim({{ safe_null('"Vendor Name"') }}) as vendor_name,
        upper(trim({{ safe_null('"Vendor No."') }}))::integer as vendor_id,
        upper(trim({{ safe_null('"Province"') }})) as province_code,

        -- customer info
        {{ safe_null('"Customer No."') }} as customer_id,
        trim({{ safe_null('"Customer Name"') }}) as customer_name,

        -- product details
        cast({{ safe_null('"Item No."') }} as integer) as item_id,
        trim({{ safe_null('"Item Description"') }}) as item_description,
        ({{ safe_null('"DIN"') }})::integer as din,
        upper(trim({{ safe_null('"Item Class Code"') }})) as item_class_code,
        (CASE
            WHEN {{ safe_null('"UPC Code"') }} ~ '^[0-9]+(\.[0-9]+)?[eE]\+?[0-9]+$' THEN
                lpad(to_char({{ safe_null('"UPC Code"') }}::numeric, 'FM9999999999999999990')::text,14,'0')
            ELSE
                lpad({{ safe_null('"UPC Code"') }}::text,14,'0')
        END) AS gtin,

        -- sales metrics
        cast({{ safe_null('"Quantity"') }} as integer) as quantity_shipped,
        cast({{ safe_null('"Unit Price"') }} as numeric) as amount_with_upcharge,
        cast({{ safe_null('"Amount"') }} as numeric) as total_price

    from source
    
),

deduplicated as (

    select distinct *
    from cleaned
)

select *
from deduplicated
