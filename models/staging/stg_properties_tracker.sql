with src as (
    select * from {{ ref('properties_tracker_ops') }}
),

base as (
    select
        trim("Objekt-Nr")                                        as objekt_nr,
        trim("Kunde")                                            as customer_name,
        trim("Adresse")                                          as address,

        try_cast(
            nullif(regexp_replace("Baujahr", '[^0-9]', '', 'g'), '')
            as integer
        )                                                        as year_built,

        {{ parse_number('"Wohnfläche m2"') }}                    as _area_parsed,

        "Heizung"                                                as heating_raw,
        {{ normalize_heating('"Heizung"') }}                     as heating,

        {{ parse_number('"Verbrauch kWh/m2a"') }}                as _consumption_parsed,

        "Status"                                                 as status_raw,
        {{ normalize_property_status('"Status"') }}              as project_status,
        trim("Berater")                                          as advisor,
        {{ parse_date('"Letztes Update"') }}                     as last_update

    from src
)

select * from base