with source as (
    select * 
    from {{ source('raw_tables', 'raw_molecule_list') }}
),

cleaned as (

    select
        -- Standardized & cleaned columns
        cast({{ safe_null('program_year') }} as integer) as program_year,
        lower({{ safe_null('selected') }}) as selected,
        lower({{ safe_null('program') }}) as program,
        lower({{ safe_null('molecule_group') }}) as molecule_group,
        lower({{ safe_null('molecule_group_extended') }}) as molecule_group_extended,
        lower({{ safe_null('molecule_group_extended_packsize') }}) as molecule_group_extended_packsize,

        {{ safe_null('generic_product_number') }} as generic_product_number,
        upper({{ safe_null('supplier_code') }}) as supplier_code,
        {{ safe_null('item_description') }} as item_description,

        cast({{ safe_null('din') }} as integer) as din,
        {{ safe_null('upc') }} as upc,
        CASE
            WHEN {{ safe_null('gtin') }} ~ '^[0-9]+(\.[0-9]+)?[eE]\+?[0-9]+$' THEN
                lpad(to_char({{ safe_null('gtin') }}::numeric, 'FM9999999999999999990')::text,14,'0')
            ELSE
                lpad({{ safe_null('gtin') }}::text,14,'0')
        END AS gtin,

        CASE
            WHEN {{ safe_null('gtin_no_zeros') }} ~ '^[0-9]+(\.[0-9]+)?[eE]\+?[0-9]+$' THEN
                to_char({{ safe_null('gtin_no_zeros') }}::numeric, 'FM9999999999999999990')::text
            ELSE
                {{ safe_null('gtin_no_zeros') }}::text
        END AS gtin_no_zeros,

        cast({{ safe_null('mckesson_item_number') }} as bigint) as mckesson_item_number,
        cast({{ safe_null('kf_item_number') }} as bigint) as kf_item_number,
        cast({{ safe_null('imperial_item_number_bc') }} as bigint) as imperial_item_number_bc,
        cast({{ safe_null('imperial_item_number_mb_sk_ab') }} as bigint) as imperial_item_number_mb_sk_ab,
        {{ safe_null('supplier_product_number') }} as supplier_product_number,

        lower({{ safe_null('product_form') }}) as product_form,
        {{ safe_null('product_strength') }} as product_strength,
        {{ safe_null('product_format') }} as product_format,

        lower({{ safe_null('generic_brand_otc') }}) as generic_brand_otc,
        lower({{ safe_null('generic_partner') }}) as generic_partner,
        lower({{ safe_null('brand_reference') }}) as brand_reference,

        {{ safe_null('mlp_price_drops') }} as mlp_price_drops,
        cast({{ safe_null('last_year_rate_offer') }} as float) as last_year_rate_offer,
        cast({{ safe_null('best_secondary_rate') }} as float) as best_secondary_rate,
        cast({{ safe_null('rec_rate') }} as float) as rec_rate,
        cast({{ safe_null('draw_rate') }} as float) as draw_rate,

        lower({{ safe_null('contract_partner') }}) as contract_partner,
        lower({{ safe_null('contract_status') }}) as contract_status,
        lower({{ safe_null('program_scenario') }}) as program_scenario,
        cast({{ safe_null('max_rate') }} as float) as max_rate,

        {{ safe_null('assigned_supplier') }} as assigned_supplier,
        {{ safe_null('secondary_supplier') }} as secondary_supplier,
        {{ safe_null('other') }} as other,

        {{ safe_null('no_bid_zero') }} as no_bid_zero,
        {{ safe_null('single_source_ss') }} as single_source_ss,
        {{ safe_null('updated') }} as updated,

        {{ safe_null('internal_comments') }} as internal_comments,
        {{ safe_null('rec_comments') }} as rec_comments,
        {{ safe_null('compliant_issues_comments') }} as compliant_issues_comments,
        lower({{ safe_null('status') }}) as status,

        {{ safe_null('compliant_formulary_sku') }} as compliant_formulary_sku,
        {{ safe_null('on_compliance') }} as on_compliance,
        {{ safe_null('nb_compliance') }} as nb_compliance,
        {{ safe_null('ns_compliance') }} as ns_compliance,
        {{ safe_null('pe_compliance') }} as pe_compliance,
        {{ safe_null('nl_compliance') }} as nl_compliance,
        {{ safe_null('bc_compliance') }} as bc_compliance,
        {{ safe_null('ab_compliance') }} as ab_compliance,
        {{ safe_null('sk_compliance') }} as sk_compliance,
        {{ safe_null('mb_compliance') }} as mb_compliance,

        {{ safe_null('previous_program') }} as previous_program,
        cast({{ safe_null('previous_max_rate') }} as float) as previous_max_rate,
        {{ safe_null('previous_assigned_supplier') }} as previous_assigned_supplier,

        cast({{ safe_null('priority') }} as integer) as priority,
        cast({{ safe_null('auto_sub_priority') }} as integer) as auto_sub_priority,
        cast({{ safe_null('full_group_total') }} as float) as full_group_total,
        cast({{ safe_null('grx_group_total') }} as float) as grx_group_total,
        cast({{ safe_null('rec_value') }} as float) as rec_value,
        cast({{ safe_null('max_value') }} as float) as max_value,
        cast({{ safe_null('max_value_full_group') }} as float) as max_value_full_group,
        cast({{ safe_null('max_value_grx_group') }} as float) as max_value_grx_group,

        {{ safe_null('range_low_mid_high') }} as range_low_mid_high,
        cast({{ safe_null('no_assigned_suppliers') }} as integer) as no_assigned_suppliers,
        {{ safe_null('nwda_description') }} as nwda_description,
        {{ safe_null('crm_id') }} as crm_id,

        cast({{ safe_null('q1_rec') }} as float) as q1_rec,
        cast({{ safe_null('q2_rec') }} as float) as q2_rec,
        cast({{ safe_null('q3_rec') }} as float) as q3_rec,
        cast({{ safe_null('q4_rec') }} as float) as q4_rec,

        {{ safe_null('program_value') }} as program_value

    from source
), 

deduplicated as (

    select distinct *
    from cleaned

)

select *
from deduplicated