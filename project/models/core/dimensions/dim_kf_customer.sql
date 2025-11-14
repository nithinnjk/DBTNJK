with source as (

    select * from {{ ref('int_kohl_and_frisch') }}

),

transformed as (

    select
        pch_number,
        pch_store_name,
        store_id,
        store_name,
        store_province
    from source

),

deduplicated as (

    select distinct *
    from transformed

)

select *
from deduplicated