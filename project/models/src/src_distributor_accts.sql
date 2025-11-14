with source as (

    select * 
    from {{ source('raw_tables', 'raw_distributor_accts') }}

),

cleaned as (

    select

        {{ safe_null('store_no') }}                        as store_id,
        cast({{ safe_null('active') }} as integer)         as is_active,
        {{ safe_null('customer_no') }}                     as customer_id,
        trim({{ safe_null('distributor') }})               as distributor_code,
        trim({{ safe_null('comments') }})                  as comments,
        trim({{ safe_null('ltc') }})                       as ltc

    from source

)

, deduplicated as (

    select distinct *
    from cleaned
)

select *
from deduplicated