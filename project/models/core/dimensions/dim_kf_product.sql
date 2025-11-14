with source as (

    select * from {{ ref('int_kohl_and_frisch') }}

),

transformed as (

    select
        item_id,
        item_description,
        item_type,
        program,
        molecule_group_extended,
        upc,
        brand_generic_flag
    from source

),

deduplicated as (

    select distinct *
    from transformed

)

select *
from deduplicated