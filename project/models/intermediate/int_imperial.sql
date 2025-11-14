with imperial as (
    select *
    from {{ ref('src_imperial') }}
),

distributor_accts as (
    select *
    from {{ ref('src_distributor_accts') }}
),

molecule_list as (
    select *
    from {{ ref('src_molecule_list') }}
),

transformed as (

    select
        -- base fields
        i.invoice_date,
        i.vendor_name,
        i.province_code,
        i.customer_id,
        i.customer_name,
        i.item_id,
        i.item_description,
        i.din,
        i.item_class_code,
        i.gtin,
        i.quantity_shipped,
        i.amount_with_upcharge,

        da.store_id as pch_number,

        ROUND(case
            when i.province_code = 'SK' then i.amount_with_upcharge / 1.065
            when i.province_code = 'AB' then i.amount_with_upcharge / 1.075
            when i.province_code = 'MB' then i.amount_with_upcharge
            when i.province_code = 'BC' then i.amount_with_upcharge / 1.08
            else null
        end,2) as amount_less_upcharge,

        case 
            when i.province_code in ('AB', 'MB', 'SK') then ml.draw_rate
            else null
        end as draw_rate,

{#         case
            when i.gtin like '6369101313' then 0.6
            when i.gtin like '1697359000357' then 0.1
            when i.gtin like '0107540178000059' then 0.55
            when i.gtin like '697359000321' then 0.1
            when i.gtin like '697359000334' then 0.1
            when i.gtin like '697359000394' then 0.8
            when i.gtin like '697359002689' then 0.55
            when i.gtin like '754017800019' then 0.2
            when i.gtin like '77131325373' then 0
            when i.gtin like '890409113323' then 0
            when i.gtin like '890110702895' then 0.45
            when i.gtin like '0083424001845' then 0.5
            when i.gtin like '0106973590003208' then 0.1
            when i.gtin like '106973590003215' then 0.1
            when i.gtin like '834324001463' then 0.04
            when i.gtin like '697359000300' then 0.45
            when i.gtin like '754017300077' then 0
            when i.gtin like '7540178000' then 0.4
            when i.gtin like '6369110032' then 0.1
            when i.gtin like '77131325167' then 0
            when i.gtin like '771313201339' then 0
            when i.gtin like '771313205412' then 0
            when i.gtin like '0106973590003215' then 0.09
            when i.gtin like '107540178000059' then 0.4
            else null
        end as draw_rate,#}

        case 
            when i.province_code in ('AB', 'MB', 'SK')
                then ml.rec_rate
            else null
        end as rec_rate,

        {#case
            when i.gtin like '6369101313' then 0.6
            when i.gtin like '1697359000357' then 0.15
            when i.gtin like '0107540178000059' then 0.56
            when i.gtin like '697359000321' then 0.1
            when i.gtin like '697359000334' then 0.1
            when i.gtin like '697359000394' then 0.8
            when i.gtin like '697359002689' then 0.55
            when i.gtin like '754017800019' then 0.2
            when i.gtin like '77131325373' then 0.05
            when i.gtin like '890409113323' then 0.15
            when i.gtin like '890110702895' then 0.45
            when i.gtin like '0083424001845' then 0.5
            when i.gtin like '0106973590003208' then 0.1
            when i.gtin like '106973590003215' then 0.1
            when i.gtin like '834324001463' then 0.05
            when i.gtin like '697359000300' then 0.45
            when i.gtin like '754017300077' then 0.4
            when i.gtin like '7540178000' then 0.4
            when i.gtin like '6369110032' then 0.1
            when i.gtin like '77131325167' then 0.03
            when i.gtin like '771313201339' then 0.03
            when i.gtin like '771313205412' then 0.03
            when i.gtin like '0106973590003215' then 0.1
            when i.gtin like '107540178000059' then 0.4
            else null
        end as rec_rate,#}

        case
            WHEN i.vendor_name LIKE '%LUPIN PHARMA CANADA LIMITED%' THEN 'RIV'
            WHEN i.vendor_name LIKE '%ORIMED PHARMA INC.%' THEN 'JAP'
            WHEN i.vendor_name LIKE '%ANGITA PHARMA INC.%' THEN 'JAP'
            WHEN i.vendor_name LIKE '%MANTRA PHARMA INC.%' THEN 'MNT'
            WHEN i.vendor_name LIKE '%TEVA CANADA (EFT)%' THEN 'TEV'
            WHEN i.vendor_name LIKE 'GLENMARK Pharmaceuticals Canada Inc.%' THEN 'GLN'
            WHEN i.vendor_name LIKE 'SUN PHARMA CANADA INC.%' THEN 'TAR'
            WHEN i.vendor_name LIKE 'JUNO PHARMA CANADA INC.%' THEN 'JPI'
            WHEN i.vendor_name LIKE 'PHARMARIS CANADA INC.%' THEN 'PHC'
            WHEN i.vendor_name LIKE 'AA PHARMA INC%' THEN 'AAA'
            WHEN i.vendor_name LIKE 'ABBOTT LABORATORIES CO.%' THEN 'ABB'
            WHEN i.vendor_name LIKE 'ABBVIE CORPORATION%' THEN 'ABV'
            WHEN i.vendor_name LIKE 'ALCON CANADA INC.%' THEN 'ALC'
            WHEN i.vendor_name LIKE 'ALLERGAN INC.%' THEN 'ALL'
            WHEN i.vendor_name LIKE 'AMGEN CANADA INC.%' THEN 'AMN'
            WHEN i.vendor_name LIKE 'ANB CANADA INC.%' THEN 'ANB'
            WHEN i.vendor_name LIKE 'APOTEX INC.%' THEN 'APX'
            WHEN i.vendor_name LIKE 'ARALEZ PHARMACEUTICALS CANADA%' THEN 'TPC'
            WHEN i.vendor_name LIKE 'ASCENSIA DIABETES CARE%' THEN 'ADI'
            WHEN i.vendor_name LIKE 'ASPEN PHARMACARE CANADA INC.%' THEN 'APE'
            WHEN i.vendor_name LIKE 'ASTELLAS PHARMA INC.%' THEN 'ASI'
            WHEN i.vendor_name LIKE 'ASTRAZENECA%' THEN 'AST'
            WHEN i.vendor_name LIKE 'AUROPHARMA%' THEN 'AUP'
            WHEN i.vendor_name LIKE 'BAUSCH HEALTH, CANADA INC.%' THEN 'VCN'
            WHEN i.vendor_name LIKE 'BAYER CANADA%' THEN 'BAH'
            WHEN i.vendor_name LIKE 'BECTON DICKINSON CANADA INC.%' THEN 'BDI'
            WHEN i.vendor_name LIKE 'BGP PHARMA ULC. C/O ACCURISTIX%' THEN 'BGP'
            WHEN i.vendor_name LIKE 'BIOSYENT PHARMA INC.%' THEN 'BPI'
            WHEN i.vendor_name LIKE 'BOEHRINGER INGELHEIM%' THEN 'BOE'
            WHEN i.vendor_name LIKE 'BRISTOL-MYERS SQUIBB PHARMA.%' THEN 'BQU'
            WHEN i.vendor_name LIKE 'CARDINAL HEALTH CANADA%' THEN 'CON'
            WHEN i.vendor_name LIKE 'CIPHER PHARMACEUTICALS INC.%' THEN 'CPJ'
            WHEN i.vendor_name LIKE 'DORMER LABORATORIES INC.%' THEN 'DOR'
            WHEN i.vendor_name LIKE 'DR. REDDY''S LAB CANADA INC.%' THEN 'DRD'
            WHEN i.vendor_name LIKE 'DUCHESNAY INC.%' THEN 'DUI'
            WHEN i.vendor_name LIKE 'ELI LILLY CANADA INC.%' THEN 'LIL'
            WHEN i.vendor_name LIKE 'ERFA C/O MCKESSON LOGISTICS%' THEN 'ERF'
            WHEN i.vendor_name LIKE 'FERRING%' THEN 'FEI'
            WHEN i.vendor_name LIKE 'FRESENIUS KABI%' THEN 'FKC'
            WHEN i.vendor_name LIKE 'GALDERMA CANADA INC.%' THEN 'GAC'
            WHEN i.vendor_name LIKE 'GLAXO SMITH KLINE C/O UPS SCS%' THEN 'GSK'
            WHEN i.vendor_name LIKE 'GLENMARK PHARMACEUTICAL%' THEN 'GLN'
            WHEN i.vendor_name LIKE 'HLS THERAPEUTICS INC.%' THEN 'HLS'
            WHEN i.vendor_name LIKE 'HOFFMANN LA ROCHE LTD.%' THEN 'HLR'
            WHEN i.vendor_name LIKE 'JAMIESON LABORATORIES LTD.%' THEN 'JAM'
            WHEN i.vendor_name LIKE 'JAMP PHARMA CORPORATION%' THEN 'JAP'
            WHEN i.vendor_name LIKE 'JANSSEN%' THEN 'JNO'
            WHEN i.vendor_name LIKE 'JOHNSON & JOHNSON CONSUMER%' THEN 'JJC'
            WHEN i.vendor_name LIKE 'LABORATOIRE RIVA INC.%' THEN 'RIV'
            WHEN i.vendor_name LIKE 'LEO PHARMA INC.%' THEN 'LEO'
            WHEN i.vendor_name LIKE 'LUNDBECK CANADA INC.%' THEN 'LUN'
            WHEN i.vendor_name LIKE 'LUPIN PHARMA CANADA LIMITED%' THEN 'LPN'
            WHEN i.vendor_name LIKE 'LYNDEN INT. LOGISTICS (SHIRE)%' THEN 'SCI'
            WHEN i.vendor_name LIKE 'MARCAN PHARMACEUTICALS%' THEN 'MRC'
            WHEN i.vendor_name LIKE 'MEDEXUS INC.%' THEN 'MDX'
            WHEN i.vendor_name LIKE 'MERCK CANADA INC.%' THEN 'MSD'
            WHEN i.vendor_name LIKE 'MINT PHARMACEUTICALS%' THEN 'MPH'
            WHEN i.vendor_name LIKE 'MYLAN PHARMACEUTICALS ULC%' THEN 'MYL'
            WHEN i.vendor_name LIKE 'NATCO PHARMA (CANADA) INC.%' THEN 'NTC'
            WHEN i.vendor_name LIKE 'NOVARTIS PHARMACEUTICALS%' THEN 'NPC'
            WHEN i.vendor_name LIKE 'NOVO NORDISK CANADA%' THEN 'NNM'
            WHEN i.vendor_name LIKE 'ODAN LABORATORIES LTD.%' THEN 'ODN'
            WHEN i.vendor_name LIKE 'OTSUKA CANADA PHARMACEUTICAL%' THEN 'OTS'
            WHEN i.vendor_name LIKE 'PALADIN%' THEN 'PLI'
            WHEN i.vendor_name LIKE 'PENDOPHARM (DIV. PHRMASCIENCE)%' THEN 'PPI'
            WHEN i.vendor_name LIKE 'PFIZER CANADA ULC%' THEN 'PFC'
            WHEN i.vendor_name LIKE 'PHARMASCIENCE INC.%' THEN 'PMS'
            WHEN i.vendor_name LIKE 'PURDUE PHARMA%' THEN 'PFR'
            WHEN i.vendor_name LIKE 'ROUGIER PHARMA (TEVA)%' THEN 'TEV'
            WHEN i.vendor_name LIKE 'SANDOZ CANADA INC.%' THEN 'SDZ'
            WHEN i.vendor_name LIKE 'SANOFI CONSUMER HEALTH INC.%' THEN 'SAC'
            WHEN i.vendor_name LIKE 'SANOFI PASTEUR%' THEN 'SPL'
            WHEN i.vendor_name LIKE 'SANOFI-AVENTIS CANADA INC.%' THEN 'SAC'
            WHEN i.vendor_name LIKE 'SERVIER CANADA INC.%' THEN 'SEV'
            WHEN i.vendor_name LIKE 'SHIRE PHARMA CANADA ULC%' THEN 'SCI'
            WHEN i.vendor_name LIKE 'STERIMAX INC.%' THEN 'SMI'
            WHEN i.vendor_name LIKE 'STERI MAX INC.%' THEN 'SMI'
            WHEN i.vendor_name LIKE 'SUNOVION PHARMACEUTICALS, INC.%' THEN 'SPH'
            WHEN i.vendor_name LIKE 'TAKEDA CANADA%' THEN 'NYC'
            WHEN i.vendor_name LIKE 'TARO PHARMACEUTICALS INC.%' THEN 'TAR'
            WHEN i.vendor_name LIKE 'TEVA CANADA LTD%' THEN 'TEV'
            WHEN i.vendor_name LIKE 'U.C.B. CANADA INC.%' THEN 'UBC'
            WHEN i.vendor_name LIKE 'UPJOHN CANADA ULC%' THEN 'UPJ'
            WHEN i.vendor_name LIKE 'VALEANT CANADA LTEE/LTD.%' THEN 'VCN'
            WHEN i.vendor_name LIKE 'VALNEVA CANADA C/O ACCURISTIX%' THEN 'VAL'
            WHEN i.vendor_name LIKE 'AA PHARMA INC. (NC)%' THEN 'AAA'
            WHEN i.vendor_name LIKE 'OTSUKA CANADA PHARMACEUTICAL INC.%' THEN 'OTS'
            WHEN i.vendor_name LIKE 'ACCEL PHARMA INC%' THEN 'ACE'
            WHEN i.vendor_name LIKE 'ROCHE DIABETES CARE%' THEN 'RDH'
            WHEN i.vendor_name LIKE 'HOFFMANN-La ROCHE LIMITED%' THEN 'HLR'
            WHEN i.vendor_name LIKE 'ACCORD HEALTHCARE INC.%' THEN 'AHC'
            WHEN i.vendor_name LIKE 'TEVA CANADA LIMITED%' THEN 'TEV'
            WHEN i.vendor_name LIKE 'SANOFI PASTEUR LIMITED%' THEN 'SPL'
            WHEN i.vendor_name LIKE 'GLAXOSMITHKLINE INC%' THEN 'GSK'
            WHEN i.vendor_name LIKE 'PF CONSUMER HEALTHCARE CANADA ULC%' THEN 'PFI'
            WHEN i.vendor_name LIKE 'TRUDELL MEDICAL INTERNATIONAL%' THEN 'TRU'
            WHEN i.vendor_name LIKE 'BAUSCH HEALTH CANADA INC.%' THEN 'VCN'
            WHEN i.vendor_name LIKE 'BGP PHARMA ULC%' THEN 'BGP'
            WHEN i.vendor_name LIKE 'JOHNSON & JOHNSON INC.%' THEN 'JJC'
            WHEN i.vendor_name LIKE 'ASTRAZENECA CANADA INC.%' THEN 'AST'
            WHEN i.vendor_name LIKE 'BOEHRINGER INGELHEIM (CANADA) Ltd.%' THEN 'BOE'
            WHEN i.vendor_name LIKE 'PALADIN LABS INC.%' THEN 'PLI'
            WHEN i.vendor_name LIKE 'AURO PHARMA INC%' THEN 'AUP'
            WHEN i.vendor_name LIKE 'AURO PHARMA%' THEN 'AUP'
            WHEN i.vendor_name LIKE 'SANOFI-AVENTIS CANADA INC%' THEN 'SAC'
            WHEN i.vendor_name LIKE 'DR. REDDY''S LABORATORIES EFT%' THEN 'DRD'
            WHEN i.vendor_name LIKE 'ROUGIER PHARMA (TEVA-EFT)%' THEN 'TEV'
            WHEN i.vendor_name LIKE 'SMI' THEN 'SMI' -- placeholder (keeps mapping present)
            WHEN i.vendor_name LIKE 'STERI MAX INC.%' THEN 'SMI'
            WHEN i.vendor_name LIKE 'NOVARTIS PHARMA CANADA INC.%' THEN 'NPC'
            WHEN i.vendor_name LIKE 'BAYER INC.%' THEN 'BAH'
            WHEN i.vendor_name LIKE 'FERRING PHARMACEUTICALS%' THEN 'FEI'
            WHEN i.vendor_name LIKE 'GlaxoSmithKline Cons Healthcare Inc.%' THEN 'GSK'
            WHEN i.vendor_name LIKE 'PENDOPHARM, a division of%' THEN 'PPI'
            WHEN i.vendor_name LIKE 'PURDUE PHARMA (NC)%' THEN 'PFR'
            WHEN i.vendor_name LIKE 'XENEX LABS%' THEN 'XEN'
            WHEN i.vendor_name LIKE 'JONES PACKAGING INC.%' THEN 'JON'
            WHEN i.vendor_name LIKE 'PHARMASYSTEMS%' THEN 'PHS'
            WHEN i.vendor_name LIKE 'UCB CANADA INC.%' THEN 'UBC'
            WHEN i.vendor_name LIKE 'KNIGHT THERAPEUTICS INC.%' THEN 'KNT'
            WHEN i.vendor_name LIKE 'DRIVE MEDICAL CANADA INC.%' THEN 'DMC'
            WHEN i.vendor_name LIKE 'LEADIANT BIOSCIENCES INC.%' THEN 'SGT'
            WHEN i.vendor_name LIKE 'ADVANTAGE SOLUTIONS INC. (Prestige)%' THEN 'ASN'
            WHEN i.vendor_name LIKE 'ALTIUS HEALTHCARE INC.%' THEN 'APR'
            WHEN i.vendor_name LIKE 'JANSSEN INC. (NC)%' THEN 'JNO'
            WHEN i.vendor_name LIKE 'ASCENSIA DIABETES CARE CANADA INC.%' THEN 'ADI'
            WHEN i.vendor_name LIKE 'HILL DERMACEUTICALS, INC.%' THEN 'HID'
            WHEN i.vendor_name LIKE 'AMG MEDICAL INC.%' THEN 'AMG'
            WHEN i.vendor_name LIKE 'TAKEDA CANADA INC.%' THEN 'NYC'
            WHEN i.vendor_name LIKE 'MEDISCA PHARMACEUTIQUE INC%' THEN 'MDS'
            WHEN i.vendor_name LIKE 'GALENOVA%' THEN 'GNI'
            WHEN i.vendor_name LIKE 'VALNEVA CANADA INC.%' THEN 'VAV'
            WHEN i.vendor_name LIKE 'BRISTOL-MYERS SQUIBB CANADA%' THEN 'BQU'
            WHEN i.vendor_name LIKE 'ASPEN CANADA INC.%' THEN 'APE'
            WHEN i.vendor_name LIKE 'SEARCHLIGHT PHARMA INC.%' THEN 'PMS'
            WHEN i.vendor_name LIKE 'ABBOTT NUTRITION%' THEN 'ABB'
            WHEN i.vendor_name LIKE 'BIOSYENT PHARMA INC%' THEN 'BPI'
            WHEN i.vendor_name LIKE 'ABBOTT DIABETES CARE%' THEN 'ADC'
            WHEN i.vendor_name LIKE 'METHAPHARM INC.%' THEN 'MPA'
            WHEN i.vendor_name LIKE 'JAMIESON LABS%' THEN 'JAM'
            WHEN i.vendor_name LIKE 'JAMP PHARMA%' THEN 'JAP'
            WHEN i.vendor_name LIKE 'TaroPharma%' THEN 'TAR'
            WHEN i.vendor_name LIKE 'MARCAN PHARMACEUTICALS INC.%' THEN 'MRC'
            WHEN i.vendor_name LIKE 'VALEO PHARMA INC.%' THEN 'VAL'
            WHEN i.vendor_name LIKE 'MALLINCKRODT CANADA ULC%' THEN 'MNK'
            WHEN i.vendor_name LIKE 'SHIRE CANADA INC.%' THEN 'SCI'
            WHEN i.vendor_name LIKE 'MINT PHARMACEUTICALS INC.%' THEN 'MPH'
            WHEN i.vendor_name LIKE 'Hikma Canada%' THEN 'HIK'
            WHEN i.vendor_name LIKE 'ASTELLAS PHARMA CANADA, INC.%' THEN 'ASI'
            WHEN i.vendor_name LIKE 'VITA HEALTH PRODUCTS INC.%' THEN 'VIT'
            WHEN i.vendor_name LIKE 'Dr. REDDY''S LABORATORIES CANADA INC.%' THEN 'DRD'
            WHEN i.vendor_name LIKE 'AURIUM PHARMA INC.%' THEN 'AUR'
            WHEN i.vendor_name LIKE 'LIFESCAN CANADA ULC%' THEN 'LIF'
            WHEN i.vendor_name LIKE 'VOLO HEALTHCARE, INC.%' THEN 'VOH'
            WHEN i.vendor_name LIKE 'RIVA LABORATORY INC.%' THEN 'RIV'
            WHEN i.vendor_name LIKE 'EMD INC.%' THEN 'EMD'
            WHEN i.vendor_name LIKE 'OMEGA LABORATORIES LTD.%' THEN 'OMG'
            WHEN i.vendor_name LIKE 'INDIVIOR UK LTD.%' THEN 'IDV'
            WHEN i.vendor_name LIKE 'ERFA CANADA 2012 INC.%' THEN 'ERF'
            WHEN i.vendor_name LIKE 'WAMPOLE, division of Jamp Pharma Corp.%' THEN 'WAM'
            WHEN i.vendor_name LIKE 'WN PHARMACEUTICALS LTD.%' THEN 'WNP'
            WHEN i.vendor_name LIKE 'PURITY LIFE HEALTH PRODUCTS LLP%' THEN 'PLH'
            WHEN i.vendor_name LIKE 'AIRWAY SURGICAL%' THEN 'ARW'
            WHEN i.vendor_name LIKE 'MERZ PHARMA CANADA LTD.%' THEN 'MER'
            WHEN i.vendor_name LIKE 'NOVARTIS PHARMA (NARCOTICS)%' THEN 'NPC'
            WHEN i.vendor_name LIKE 'PF CONSUMER HEALTHCARE ULC%' THEN 'PPI'
            WHEN i.vendor_name LIKE 'GLAXOSMITHKLINE CONSUMER%' THEN 'GSK'
            WHEN i.vendor_name LIKE 'LIFESCAN CANADA LTD.%' THEN 'LIF'
            WHEN i.vendor_name LIKE 'ABBOTT LABORATORIES (DIABETES)%' THEN 'ADC'
            WHEN i.vendor_name LIKE 'BAYER CANADA INC.%' THEN 'BAH'
            WHEN i.vendor_name LIKE 'CHURCH & DWIGHT CANADA CORP.%' THEN 'CDC'
            WHEN i.vendor_name LIKE 'ATLAS LABORATORIES INC.%' THEN 'ATL'
            WHEN i.vendor_name LIKE 'BIOCODEX CANADA INC.%' THEN 'BDX'
            WHEN i.vendor_name LIKE 'FRESENIUS KABI CANADA LTD.%' THEN 'FKC'
            WHEN i.vendor_name LIKE 'LUPIN PHARMA CANADA LTD.%' THEN 'LPN'
            WHEN i.vendor_name LIKE 'PF CONSUMER HEALTHCARE CANADA ULC (NC)%' THEN 'PFI'
            WHEN i.vendor_name LIKE 'PFIZER CANADA ULC.%' THEN 'PFC'
            WHEN i.vendor_name LIKE 'TELIGENT CANADA INC.%' THEN 'TEL'
            WHEN i.vendor_name LIKE 'MAXIMA PHARMACEUTICALS%' THEN 'MXP'
            WHEN i.vendor_name LIKE 'XENEX LABORATORIES INC.%' THEN 'XEN'
            WHEN i.vendor_name LIKE 'KNIGHT THERAPEUTICS%' THEN 'KNT'
            WHEN i.vendor_name LIKE 'GALENOVA INC.%' THEN 'GNI'
            WHEN i.vendor_name LIKE 'TELIGENT CANADA%' THEN 'TEL'
            WHEN i.vendor_name LIKE 'GlaxoSmithKline Cons Healthcare ULC%' THEN 'GSK'
            WHEN i.vendor_name LIKE 'GlaxoSmithKline Consumer Healthcare ULC%' THEN 'GSK'
            WHEN i.vendor_name LIKE 'UPJOHN CANADA ULC%' THEN 'PFC'
            WHEN i.vendor_name LIKE '%ALLERGAN INC.%' THEN 'ACS'  -- multiple mappings for ALLERGAN in your list; choose one (ACS)
            WHEN i.vendor_name LIKE '%AA PHARMA INC.%' THEN 'AAA'
            WHEN i.vendor_name LIKE 'JUNO PHARMACEUTICALS%' THEN 'MDA'
            WHEN i.vendor_name LIKE 'HLS THERAPEUTICS INC.%' THEN 'NPC'
            WHEN i.vendor_name LIKE 'VALEANT CANADA LTEE/LTD.%' THEN 'MCN'
            WHEN i.vendor_name LIKE 'PFIZER CANADA ULC%' THEN 'PFI'
            WHEN i.vendor_name LIKE 'ASPEN PHARMACARE CANADA INC.%' THEN 'TPH'
            WHEN i.vendor_name LIKE 'ASTELLAS PHARMA INC.%' THEN 'ASP'
            WHEN i.vendor_name LIKE 'GSK CONSUMER HEALTHCARE ULC%' THEN 'PFI'
            WHEN i.vendor_name LIKE 'PFIZER CANADA ULC%' THEN 'HPH'
            WHEN i.vendor_name LIKE 'SANOFI-AVENTIS CANADA INC.%' THEN 'BQU'
            WHEN i.vendor_name LIKE 'CARDINAL HEALTH CANADA%' THEN 'SMD'
            WHEN i.vendor_name LIKE '%LOGISTIC SUPPORT UNIT INC(LSU)%' THEN 'LSU'
            WHEN i.vendor_name LIKE '%GILEAD SCIENCES CANADA INC.%' THEN 'GSI'
            WHEN i.vendor_name LIKE '%AUTO CONTROL MEDICAL INC.%' THEN 'AUM'
            WHEN i.vendor_name LIKE '%BERRY PLASTICS%' THEN 'BEY'
            WHEN i.vendor_name LIKE '%ECOLOPHARM INC%' THEN 'ECO'
            WHEN i.vendor_name LIKE '%MEDICAL MART SUPPLIES WEST LTD%' THEN 'MML'
            WHEN i.vendor_name LIKE '%PURITY LIFE HEALTH PRODUCTS%' THEN 'PLH'
            WHEN i.vendor_name LIKE '%RECKITT BENCKISER%' THEN 'RCO'
            WHEN i.vendor_name LIKE '%W.N. PHARMACEUTICALS%' THEN 'WNP'
            WHEN i.vendor_name LIKE '%ORAL SCIENCE INC%' THEN 'OSI'
            WHEN i.vendor_name LIKE '%NESTLE CANADA%' THEN 'NES'
            WHEN i.vendor_name LIKE '%PROCTER & GAMBLE%' THEN 'PGA'
            WHEN i.vendor_name LIKE '%EDGEWELL PERSONAL CARE CANADA%' THEN 'EDW'
            WHEN i.vendor_name LIKE '%KRUGER PRODUCTS%' THEN 'SCO'
            WHEN i.vendor_name LIKE '%XEDITON PHARMACEUTICALS INC.%' THEN 'XPT'
            WHEN i.vendor_name LIKE '%CELOPHARMA C/O LSU INC.%' THEN 'CEI'
            WHEN i.vendor_name LIKE '%ELVIUM LIFE SCIENCES GP INC.%' THEN 'ELV'
            WHEN i.vendor_name LIKE '%EISAI LTD.%' THEN 'EIS'
            WHEN i.vendor_name LIKE '%HILL DERMACEUTICALS%' THEN 'HID'
            WHEN i.vendor_name LIKE '%PCCA CORPORATION%' THEN 'PCC'
            WHEN i.vendor_name LIKE '%3M CANADA%' THEN 'TMC'
            WHEN i.vendor_name LIKE '%ACCEL PHARMA INC%' THEN 'ACE'
            WHEN i.vendor_name LIKE '%ACCELERA PHARMA CANADA INC.%' THEN 'ACA'
            WHEN i.vendor_name LIKE '%ACERUS PHARMACEUTICALS CORP%' THEN 'ACU'
            WHEN i.vendor_name LIKE '%ACME UNITED LTD%' THEN 'AUL'
            WHEN i.vendor_name LIKE '%ACTELION PHARMACEUTICALS%' THEN 'APC'
            WHEN i.vendor_name LIKE '%ADAPT PHARMA%' THEN 'ADP'
            WHEN i.vendor_name LIKE '%AFEXA LIFE SCIENCES%' THEN 'AFX'
            WHEN i.vendor_name LIKE '%ALERA SKIN CARE PRODUCTS INC%' THEN 'ASK'
            WHEN i.vendor_name LIKE '%ALK-Abello Pharmaceuticals Inc%' THEN 'AAP'
            WHEN i.vendor_name LIKE '%Altacomp Enterprises Inc.%' THEN 'ALT'
            ELSE null
        end as vendor_id

    from imperial i

    left join distributor_accts da
        on da.customer_id = i.customer_id::text
        and da.distributor_code like 'IMP'

    left join molecule_list ml
        on (
            trim(leading '0' from i.gtin) = trim(leading '0' from ml.upc)
            or trim(leading '0' from i.gtin) = trim(leading '0' from ml.gtin_no_zeros)
        )
)

select *
from transformed