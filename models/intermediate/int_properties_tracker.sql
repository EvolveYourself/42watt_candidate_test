with src as (
    select * from {{ ref('stg_properties_tracker') }}
),

int_properties as (

    select
        objekt_nr,
        customer_name,
        address,
        year_built,
        case when _area_parsed <= 0 then null else _area_parsed end as living_area_m2,
        heating_raw,
        heating,
        case when _consumption_parsed > 1000
             then null else _consumption_parsed end              as consumption_kwh_m2a,

        status_raw,
        project_status,
        advisor,
        last_update,
        (row_number() over (
            partition by customer_name, address, year_built, heating_raw, _consumption_parsed
            order by objekt_nr
        ) > 1)                                                   as is_duplicate

    from src
)

select * from int_properties
where not is_duplicate