with kohl_frisch as (
    select *
    from {{ ref('src_kohl_and_frisch') }}
),

distributor_accts as (
    select *
    from {{ ref('src_distributor_accts') }}
),

molecule_list as (
    select *
    from {{ ref('src_molecule_list') }}
),

store_members as (
    select *
    from {{ ref('src_store_members') }}
)

select
    k.sales_date_from,
    k.vendor_name,
    k.store_id,
    k.store_name,
    k.store_province,
    k.item_id,
    k.item_description,
    k.item_type,
    k.din,
    k.upc,
    k.quantity,
    k.total_value,

    case
        when da.distributor_code like 'K&F' then da.store_id
        else null
    end as pch_number,

    -- ✅ Join to Store Members
    sm.store_name as pch_store_name,

    -- ✅ Molecule List join + Rate logic + Program attributes
    case
        when k.upc like '6973590003352' then 0.45
        else ml.draw_rate
    end as draw_rate,

    case
        when k.upc like '6973590003352' then 0.45
        else ml.rec_rate
    end as rec_rate,

    ml.program as program,
    ml.molecule_group_extended as molecule_group_extended,
    ml.ns_compliance as compliance_flag,

    -- ✅ Derived measures
    k.total_value as less_upcharge,

    case 
        when    
            (case
                when k.upc like '6973590003352' then 0.45
                else ml.draw_rate
            end) = 0
        then 0
        else k.total_value
    end as k_and_f_qualified,

    ROUND(k.total_value::numeric *
        (case
            when k.upc like '6973590003352' then 0.45
            else ml.draw_rate::numeric
        end),2) as k_and_f_rebate,

    case
        when supplier_code like 'RAN' then 'TAR'
        when vendor_name like 'TEVA CANADA LIMITED (OTHER BRANDS)' then 'TEV'
        when vendor_name like 'AURO PHARMA INC' then 'AUP'
        when vendor_name like 'SUN PHARMA CANADA INC%' then 'TAR'
        when vendor_name like 'PHARMARIS CANADA INC. (RX DIVISION)' then 'PHC'
        when vendor_name like 'MANTRA PHARMA INC.' then 'MTP'
        when vendor_name like 'JUNO PHARMA CANADA INC.' then 'JPI'
        when vendor_name like 'HIKMA CANADA LTD.' then 'HIK'
        when vendor_name like 'AA PHARMA INC.' then 'AAA'
        when vendor_name like 'ALLERGAN CANADA INC.' then 'ALL'
        when vendor_name like 'AMGEN CANADA INC.' then 'AMN'
        when vendor_name like 'ASPEN PHARMACARE CANADA INC' then 'APE'
        when vendor_name like 'ASTELLAS PHARMA CANADA INC.' then 'ASI'
        when vendor_name like 'ASTRAZENECA' then 'AST'
        when vendor_name like 'BAYER INC. RX DIVISION' then 'BAH'
        when vendor_name like 'BGP PHARMA ULC.' then 'BGP'
        when vendor_name like 'BOEHRINGER INGELHEIM CANADA LTD.' then 'BOE'
        when vendor_name like 'BRISTOL-MYERS SQUIBB CANADA INC.' then 'BQU'
        when vendor_name like 'GLAXO SMITHKLINE' then 'GSK'
        when vendor_name like 'JANSSEN INC.' then 'JNO'
        when vendor_name like 'LEO PHARMA INC.' then 'LEO'
        when vendor_name like 'ELI LILLY CANADA INC.' then 'LIL'
        when vendor_name like 'MERCK CANADA INC.' then 'MSD'
        when vendor_name like 'NOVO NORDISK CANADA INC.' then 'NNM'
        when vendor_name like 'NOVARTIS (ALCON RX)' then 'NPC'
        when vendor_name like 'NOVARTIS PHARMACEUTICALS CANADA INC' then 'NPC'
        when vendor_name like 'PFIZER CANADA ULC' then 'PFC'
        when vendor_name like 'PURDUE PHARMA' then 'PFR'
        when vendor_name like 'PENDOPHARM DIV.OF PHARMASCIENCE INC' then 'PPI'
        when vendor_name like 'SANOFI-AVENTIS CANADA INC.' then 'SAC'
        when vendor_name like 'ARALEZ PHARMACEUTICALS CANADA INC.' then 'TPC'
        when vendor_name like 'UPJOHN CANADA ULC.' then 'UPJ'
        when vendor_name like 'BAUSCH HEALTH CANADA INC.' then 'VCN'
        when vendor_name like 'ACCORD HEALTHCARE INC.' then 'AHC'
        when vendor_name like 'APOTEX INC.' then 'APX'
        when vendor_name like 'SANDOZ CANADA INC.' then 'SDZ'
        when vendor_name like 'TEVA CANADA LIMITED' then 'TEV'
        when vendor_name like 'JAMP PHARMA CORP.(RX)' then 'JAP'
        when vendor_name like 'MINT PHARMACEUTICALS INC.' then 'MPH'
        when vendor_name like 'PHARMASCIENCE INC.' then 'PMS'
        when vendor_name like 'AURO PHARMA' then 'AUP'
        when vendor_name like 'TARO PHARMACEUTICALS INC.' then 'TAR'
        when vendor_name like 'TARO PHARMACEUTICALS(RANBAXY DIV)' then 'TAR'
        when vendor_name like 'MYLAN PHARMACEUTICALS ULC' then 'MYL'
        when vendor_name like 'ABBOTT LABORATORIES CO.' then 'ABB'
        when vendor_name like 'ABBOTT DIABETES CARE' then 'ADC'
        when vendor_name like 'ASCENSIA DIABETES CARE CANADA' then 'ADI'
        when vendor_name like 'BAYER INC.' then 'BAH'
        when vendor_name like 'LIFESCAN CANADA LTD.' then 'LIF'
        when vendor_name like 'SERVIER CANADA INC.' then 'SEV'
        when vendor_name like 'ABBVIE CORPORATION' then 'ABV'
        when vendor_name like 'ANB CANADA, INC.' then 'ANB'
        when vendor_name like 'APOBIOLOGIX -DIVISION OF APOTEX INC' then 'APB'
        when vendor_name like 'CHURCH & DWIGHT LIMITED' then 'CDC'
        when vendor_name like 'CIPHER PHARMACEUTICALS INC.' then 'CPJ'
        when vendor_name like 'DUCHESNAY INC.' then 'DUI'
        when vendor_name like 'ERFA CANADA 2012 INC.' then 'ERF'
        when vendor_name like 'FERRING INC.' then 'FEI'
        when vendor_name like 'GALDERMA CANADA INC.' then 'GAC'
        when vendor_name like 'JOHNSON & JOHNSON DISTRIBUTION' then 'JJC'
        when vendor_name like 'KNIGHT THERAPEUTICS INC.' then 'KNT'
        when vendor_name like 'LUNDBECK CANADA INC.' then 'LUN'
        when vendor_name like 'TAKEDA CANADA INC' then 'NYC'
        when vendor_name like 'PEDIAPHARM INC.' then 'PED'
        when vendor_name like 'PALADIN LABS INC.' then 'PLI'
        when vendor_name like 'SUNOVION PHARMACEUTICALS CANADA INC' then 'SPH'
        when vendor_name like 'MARCAN PHARMACEUTICALS INC.' then 'MRC'
        when vendor_name like 'RANBAXY PHARMACEUTICALS CANADA INC' then 'RAN'
        when vendor_name like 'STERIMAX INC.' then 'SMI'
        when vendor_name like 'GLENMARK PHARMACEUTICALS CANADA INC' then 'GLN'
        when vendor_name like 'ORIMED PHARMA, INC.' then 'OPH'
        when vendor_name like 'LABORATOIRES RIVA INC' then 'RIV'
        when vendor_name like 'TAROPHARMA' then 'TAR'
        when vendor_name like 'TEVA CANADA LIMITED(ACTAVIS OTC)' then 'TEV'
        when vendor_name like 'ODAN LABORATORIES LTD.' then 'ODN'
        when vendor_name like 'ALCON CANADA INC.' then 'ALC'
        when vendor_name like 'ABBOTT RAPID DIAGNOSTICS ULC' then 'ALE'
        when vendor_name like 'AMG MEDICAL INC.' then 'AMG'
        when vendor_name like 'ADVANTAGE SOLUTIONS INC.(PRESTIGE)' then 'ASN'
        when vendor_name like 'AURIUM PHARMA INC.' then 'AUR'
        when vendor_name like 'BECTON DICKINSON CANADA INC.' then 'BDI'
        when vendor_name like 'BLISTEX CORPORATION' then 'BLS'
        when vendor_name like 'BIOSYENT PHARMA INC.' then 'BPI'
        when vendor_name like 'DERMTEK PHARMA INC.' then 'DPT'
        when vendor_name like 'JAMIESON LABORATORIES LTD.' then 'JAM'
        when vendor_name like 'JONES PACKAGING INC.' then 'JON'
        when vendor_name like 'SANOFI CONSUMER HEALTH INC.' then 'SAC'
        when vendor_name like 'COLGATE PALMOLIVE CANADA INC.' then 'COL'
        when vendor_name like 'HILL DERMACEUTICALS INC' then 'HID'
        when vendor_name like 'HOFFMANN-LA ROCHE LIMITED' then 'HLR'
        when vendor_name like 'LUPIN PHARMA CANADA LIMITED' then 'LPN'
        when vendor_name like 'METHAPHARM INC.' then 'MPA'
        when vendor_name like 'OTSUKA CANADA PHARMACEUTICAL INC.' then 'OTS'
        when vendor_name like 'SEARCHLIGHT PHARMA INC.' then 'PMS'
        when vendor_name like 'UCB CANADA INC.' then 'UBC'
        when vendor_name like 'VALEO PHARMA INC.' then 'VAL'
        when vendor_name like 'SANDOZ (EUROPHARM)' then 'SDZ'
        when vendor_name like 'OMEGA LABORATORIES LTD.' then 'OMG'
        when vendor_name like 'APOTEX (HEALTH ONE)' then 'APX'
        when vendor_name like 'APOTEX INC. (P/L)' then 'APC'
        when vendor_name like 'ADVANTAGE SOLUTIONS INC.(MOBERG)' then 'ASN'
        when vendor_name like 'LABORATOIRE ATLAS' then 'ATL'
        when vendor_name like 'ROCHE DIABETES CARE' then 'RDH'
        when vendor_name like 'VITA HEALTH PROD.INC. (HEALTH ONE)' then 'VIT'
        when vendor_name like 'VITA HEALTH PRODUCTS INC.' then 'VIT'
        when vendor_name like 'CARDINAL HEALTH CANADA INC.' then 'CON'
        when vendor_name like 'GALENOVA INC.' then 'GNI'
        when vendor_name like 'GILEAD SCIENCES  INC.' then 'GSI'
        when vendor_name like 'XENEX LABORATORIES INC.' then 'XEN'
        when vendor_name like 'TELIGENT CANADA INC.' then 'TEL'
        when vendor_name like 'TARO PHARMACEUTICALS (HEALTH ONE)' then 'TAR'
        when vendor_name like 'TRUDELL MEDICAL INTERNATIONAL' then 'TRU'
        when vendor_name like 'MEDISCA PHARMACEUTIQUE INC.' then 'MDS'
        when vendor_name like 'DR REDDY LABORATIORES CANADA' then 'DRD'
        when vendor_name like 'MEDEXUS INC.' then 'MDX'
        when vendor_name like 'ALTIUS HEALTHCARE INC.' then 'APR'
        when vendor_name like 'BIOCODEX CANADA INC.' then 'BDX'
        when vendor_name like 'INDIVIOR UK LTD.' then 'IDV'
        when vendor_name like 'MALLINCKRODT CANADA ULC' then 'MNK'
        when vendor_name like 'TEVA CANADA LIMITED(ACTAVIS PHARMA)' then 'TEV'
        when vendor_name like 'BIOVENTUS COOPERATIEF U.A.' then 'BOP'
        when vendor_name like 'NATCO PHARMA (CANADA) INC.' then 'NTC'
        when vendor_name like 'DORMER LABORATORIES INC.' then 'DOR'
        when vendor_name like 'EMD INC.(RX)' then 'EMD'
        when vendor_name like 'TEVA CANADA LIMITED (ROUGIER)' then 'TEV'
        when vendor_name like 'VOLO HEALTHCARE INC.' then 'VOH'
        when vendor_name like 'SANOFI PASTEUR' then 'SPL'
        when vendor_name like 'EISAI LIMITED' then 'EIS'
        when vendor_name like 'VALNEVA CANADA INC.' then 'VAV'
        when vendor_name like 'AIRWAY SURGICAL APPLIANCES LTD.' then 'ARW'
        when vendor_name like 'HLS THERAPEUTICS INC.' then 'HLS'
        when vendor_name like 'TEVA CANADA (ACTAVIS HEALTH ONE)' then 'TEV'
        when vendor_name like 'FRESENIUS KABI CANADA' then 'FKC'
        else null
    end as vendor_id,

    case
        when brand_generic_flag = 'G' then '01-GRx'
        when brand_generic_flag = 'B' then '01-BRx'
        when brand_generic_flag like 'B - Brand' then '01-BRx'
        when brand_generic_flag like 'G - Generic' then '01-GRx'
        when brand_generic_flag like 'C - Compound' then '01-BRx'
        when item_type like '4 - OTC' then '02-OTC'
        when item_type like '3 - Health  &  Beauty' or item_type like '2 - Confectionery' then '03-FS'
        else null
    end as brand_generic_flag

from kohl_frisch k
left join distributor_accts da
    on da.customer_id = k.store_id
    and da.distributor_code like 'K&F'

left join store_members sm
    on sm.store_id = da.store_id

left join molecule_list ml
    on trim(leading '0' from k.upc) = trim(leading '0' from ml.gtin_no_zeros)