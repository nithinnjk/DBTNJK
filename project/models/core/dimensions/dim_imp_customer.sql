with source as (

    select * from {{ ref('int_imperial') }}

),

transformed as (

    select
        customer_id,
        customer_name,
        pch_number,
        province_code
    from source

),

deduplicated as (

    select distinct *
    from transformed

)

select *
from deduplicated

