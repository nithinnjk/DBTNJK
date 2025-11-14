with source as (

    select * 
    from {{ source('raw_tables', 'raw_store_members') }}

),

cleaned as (

    select
        {{ safe_null('store_no') }}                        as store_id,
        {{ safe_null('name') }}                            as store_name,
        {{ safe_null('prov') }}                            as province_code,
        {{ safe_null('region') }}                          as region,
        {{ safe_null('crm_import_id') }}                   as crm_import_id,
        {{ safe_null('start_date') }}                      as start_date_raw,
        {{ safe_null('end_date') }}                        as end_date_raw,
        cast({{ safe_null('active') }} as integer)         as is_active,
        {{ safe_null('comments') }}                        as comments,
        {{ safe_null('notes') }}                           as notes,
        cast({{ safe_null('"Start Date Number"') }} as integer) as start_date_number

    from source

),

deduplicated as (

    select distinct *
    from cleaned
)

select *
from deduplicated