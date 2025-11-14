with source as (

    select * from {{ ref('int_fj_wadden') }}

),

transformed as (

    select
        item_id,
        product_description,
        distribution_description,
        vendor_name,
        gtin
    from source

),

deduplicated as (

    select distinct *
    from transformed

)

select *
from deduplicated