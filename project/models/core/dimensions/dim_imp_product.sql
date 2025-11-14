with source as (

    select * from {{ ref('int_imperial') }}

),

transformed as (

    select
        item_id,
        item_description,
        din,
        item_class_code,
        gtin
    from source

),

deduplicated as (

    select distinct *
    from transformed

)

select *
from deduplicated