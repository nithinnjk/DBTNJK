with source as (

    select * from {{ ref('int_nuquest') }}

),

transformed as (

    select
        customer_id,
        customer_name,
        vendor_name,
        province
    from source

),

deduplicated as (

    select distinct *
    from transformed

)

select *
from deduplicated