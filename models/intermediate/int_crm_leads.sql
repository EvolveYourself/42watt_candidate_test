with src as (
    select * from {{ ref('stg_zoho_crm_leads') }}
),

int_leads as (

    select

        lead_id,
        first_name,
        last_name,
        nullif(trim(first_name || ' ' || last_name), '') as customer_name,

        email,
        phone_digits,

        created_date,

        lead_source_raw,
        lead_source,

        segment_raw,
        owner,

        deal_stage_raw,
        deal_stage,

        case when deal_stage = 'Won' then true else false end as is_won,
        case when deal_stage = 'Lost' then true else false end as is_lost,

        case
            when deal_stage in ('New', 'Qualified', 'Proposal', 'On Hold')
            then true
            else false
        end as is_open,

        case
            when _estimated_value_parsed < 0 then null
            else _estimated_value_parsed
        end as estimated_value_eur,

        building_type_raw,
        building_type,

        street,
        city,
        plz,

        year_built_raw,

        coalesce(
            try_cast(year_built_raw as integer) < 1700
            or try_cast(year_built_raw as integer) > extract(year from current_date),
            true
        ) as year_built_is_suspect,

        case
            when _living_area_parsed <= 0 then null
            else _living_area_parsed
        end as living_area_m2,

        heating_raw,
        heating_reported,
        annual_energy_kwh_reported,

        (
            row_number() over (
                partition by first_name, last_name, phone_digits
                order by lead_id
            ) > 1
        ) as is_duplicate

    from src
)

select *
from int_leads
where not is_duplicate