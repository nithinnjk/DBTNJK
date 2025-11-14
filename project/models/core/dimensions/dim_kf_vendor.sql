with source as (

    select * from {{ ref('int_kohl_and_frisch') }}

),

transformed as (

    select
        vendor_name,
        vendor_id
    from source

),

deduplicated as (

    select distinct *
    from transformed

)

select *
from deduplicated