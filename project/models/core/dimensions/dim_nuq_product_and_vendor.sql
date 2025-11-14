with source as (

    select * from {{ ref('int_nuquest') }}

),

transformed as (

    select
        item_id,
        din,
        item_description,
        gtin,
        vendor_name
    from source

),

deduplicated as (

    select distinct *
    from transformed

)

select *
from deduplicated