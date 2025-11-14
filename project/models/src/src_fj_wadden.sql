with source as (

    select * 
    from {{ source('raw_tables', 'raw_fj_wadden') }}

),

cleaned as (

    select
        -- Rename columns into snake_case
        trim({{ safe_null('"ITDESC"') }})               as product_description,
        trim({{ safe_null('"ITDES2"') }})             as distribution_description,
        {{ safe_null('"IMPDLN"') }}                         as item_id,
        upper(trim({{ safe_null('"MCDESC"') }}))          as vendor_name,
        cast({{ safe_null('"SACUS1"') }} as integer)    as customer_id,
        trim({{ safe_null('"CSCNAM"') }})                   as customer_name,
        cast({{ safe_null('"SAINV#"') }} as integer) as invoice_id,
        (CASE
            WHEN {{ safe_null('"SAITEM"') }} ~ '^[0-9]+(\.[0-9]+)?[eE]\+?[0-9]+$' THEN
                lpad(to_char({{ safe_null('"SAITEM"') }}::numeric, 'FM9999999999999999990')::text,14,'0')
            ELSE
                lpad({{ safe_null('"SAITEM"') }}::text,14,'0')
        END) as gtin,
        cast({{ safe_null('"SUMQTY"') }} as integer)     as quantity_shipped,
        cast({{ safe_null('"SUMSAL"') }} as numeric(12,2)) as invoiced_amount,
        to_date({{ safe_null('"SAINVD"') }}, 'MM/DD/YY') AS invoice_date

    from source

),

deduplicated as (

    select distinct *
    from cleaned
)

select *
from deduplicated
