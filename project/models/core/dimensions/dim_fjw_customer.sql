with source as (

    select * from {{ ref('int_fj_wadden') }}

),

transformed as (

    select
        customer_id,
        pch_code,
        customer_name
    from source

),

deduplicated as (

    select distinct *
    from transformed

)

select *
from deduplicated