with dist_accts as(
    select *
    from {{ ref('int_distributor_accts') }}
),

mckesson as (
    SELECT
        customer_id,
        customer_name,
        item_id,
        vendor_name,
        vendor_code,
        gtin,
        din,
        item_description,
        province,
        quantity_shipped,
        (quantity_shipped*price) AS amount_invoiced,
        sales_date
        from {{ ref('int_mckesson') }} 
),

nuquest AS (
    SELECT
        customer_id,
        customer_name,
        item_id,
        vendor_name,
        gtin,
        din,
        item_description,
        province,
        quantity_shipped,
        amount_invoiced,
        sales_date
    FROM {{ ref('int_nuquest') }}
),

imperial AS (
    SELECT
        customer_id,
        customer_name,
        item_id,
        vendor_name,

        gtin,
        din,
        item_description,
        province_code AS province,

        quantity_shipped,
        amount_less_upcharge AS amount_invoiced,
        invoice_date AS sales_date
    FROM {{ ref('int_imperial') }}
),

fj_wadden AS (
    SELECT
        customer_id,
        customer_name,
        item_id,
        vendor_name,

        gtin,
        NULL::INTEGER AS din,
        product_description AS item_description,
        NULL::TEXT AS province,

        quantity_shipped,
        invoiced_amount AS amount_invoiced,
        invoice_date AS sales_date
    FROM {{ ref('int_fj_wadden') }}
),

kohl_frisch AS (
    SELECT
        store_id::text AS customer_id,
        store_name AS customer_name,
        upc AS gtin,
        din,
        item_description,
        store_province AS province,
        quantity AS quantity_shipped,
        total_value AS amount_invoiced,
        sales_date_from AS sales_date
    FROM {{ ref('int_kohl_and_frisch') }}
)

SELECT
    b.store_id,
    b.customer_id,
    b.distributor_code,

    CASE
        WHEN kf.customer_id IS NOT NULL THEN kf.gtin
        WHEN f.customer_id IS NOT NULL THEN f.gtin
        WHEN i.customer_id IS NOT NULL THEN i.gtin
        WHEN m.customer_id IS NOT NULL THEN m.gtin
        WHEN n.customer_id IS NOT NULL THEN n.gtin
    END AS gtin,

    CASE
        WHEN kf.customer_id IS NOT NULL THEN kf.din::text
        WHEN f.customer_id IS NOT NULL THEN f.din::text
        WHEN i.customer_id IS NOT NULL THEN i.din::text
        WHEN m.customer_id IS NOT NULL THEN m.din::text
        WHEN n.customer_id IS NOT NULL THEN n.din::text
    END AS din,

    CASE
        WHEN kf.customer_id IS NOT NULL THEN kf.item_description
        WHEN f.customer_id IS NOT NULL THEN f.item_description
        WHEN i.customer_id IS NOT NULL THEN i.item_description
        WHEN m.customer_id IS NOT NULL THEN m.item_description
        WHEN n.customer_id IS NOT NULL THEN n.item_description
    END AS item_description,

    CASE
        WHEN kf.customer_id IS NOT NULL THEN kf.province
        WHEN f.customer_id IS NOT NULL THEN f.province
        WHEN i.customer_id IS NOT NULL THEN i.province
        WHEN m.customer_id IS NOT NULL THEN m.province
        WHEN n.customer_id IS NOT NULL THEN n.province
    END AS province,

    CASE
        WHEN kf.customer_id IS NOT NULL THEN kf.quantity_shipped
        WHEN f.customer_id IS NOT NULL THEN f.quantity_shipped
        WHEN i.customer_id IS NOT NULL THEN i.quantity_shipped
        WHEN m.customer_id IS NOT NULL THEN m.quantity_shipped
        WHEN n.customer_id IS NOT NULL THEN n.quantity_shipped
    END AS quantity_shipped,

    CASE
        WHEN kf.customer_id IS NOT NULL THEN kf.amount_invoiced
        WHEN f.customer_id IS NOT NULL THEN f.amount_invoiced
        WHEN i.customer_id IS NOT NULL THEN i.amount_invoiced
        WHEN m.customer_id IS NOT NULL THEN m.amount_invoiced
        WHEN n.customer_id IS NOT NULL THEN n.amount_invoiced
    END AS amount_invoiced,

    CASE
        WHEN kf.customer_id IS NOT NULL THEN kf.sales_date::text
        WHEN f.customer_id IS NOT NULL THEN f.sales_date::text
        WHEN i.customer_id IS NOT NULL THEN i.sales_date::text
        WHEN m.customer_id IS NOT NULL THEN m.sales_date::text
        WHEN n.customer_id IS NOT NULL THEN n.sales_date::text
    END AS sales_date

FROM dist_accts b
LEFT JOIN fj_wadden f ON b.customer_id = f.customer_id::text
LEFT JOIN imperial i ON b.customer_id = i.customer_id
LEFT JOIN mckesson m ON b.customer_id = m.customer_id::text
LEFT JOIN nuquest n ON b.customer_id = n.customer_id
LEFT JOIN kohl_frisch kf ON b.customer_id = kf.customer_id