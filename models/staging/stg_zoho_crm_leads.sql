with src as (
    select * from {{ ref('zoho_crm_leads_export') }}
),

base as (
    select
        trim("Lead Id")                                          as lead_id,
        trim("First Name")                                       as first_name,
        trim("Last Name")                                        as last_name,
        lower(trim("Email"))                                     as email,
        nullif(regexp_replace("Phone", '[^0-9]', '', 'g'), '')   as phone_digits,

        {{ parse_date('"Created Date"') }}                       as created_date,

        "Lead Source"                                            as lead_source_raw,
        {{ normalize_lead_source('"Lead Source"') }}             as lead_source,
        trim("Segment")                                          as segment_raw,
        trim("Owner")                                            as owner,

        "Deal Stage"                                             as deal_stage_raw,
        {{ normalize_deal_stage('"Deal Stage"') }}               as deal_stage,

        {{ parse_number('"Estimated Value"') }}                  as _estimated_value_parsed,

        "Building Type"                                          as building_type_raw,
        {{ normalize_building_type('"Building Type"') }}         as building_type,

        trim("Street")                                           as street,
        trim("City")                                             as city,
        {{ normalize_postcode('"PLZ"') }}                        as plz,

        "Year Built"                                             as year_built_raw,
        {{ parse_number('"Living Area (m2)"') }}                 as _living_area_parsed,
        "Heating"                                                as heating_raw,
        {{ normalize_heating('"Heating"') }}                     as heating_reported,
        {{ parse_number('"Annual Energy (kWh)"') }}              as annual_energy_kwh_reported
    from src
)

select *
from base