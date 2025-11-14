with source as (

    select * from {{ ref('int_imperial') }}

),

transformed as (

    select
        vendor_id,
        vendor_name
    from source

),

deduplicated as (

    select distinct *
    from transformed

)

select *
from deduplicated