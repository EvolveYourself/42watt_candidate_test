with src as (
    select * from {{ ref('funding_tracker') }}
),

base as (
    select
        trim("Antrag-ID")                                        as application_id,

        trim("Referenz")                                         as reference_raw,

        case
            when upper(trim("Referenz")) like 'OBJ%'
                then 'OBJ-' || regexp_replace(upper(trim("Referenz")), '[^0-9]', '', 'g')
            else trim("Referenz")
        end                                                      as objekt_ref,

        case
            when upper(trim("Referenz")) like 'OBJ%'              then 'objekt'
            when upper(trim("Referenz")) like 'L-%'               then 'lead_id'
            when trim("Referenz") is null or trim("Referenz") = '' then 'missing'
            when regexp_matches(trim("Referenz"), '^[A-Za-zÄÖÜäöüß ]+$') then 'surname_only'
            else 'other'
        end                                                      as reference_type,

        "Programm"                                               as programme_raw,
        {{ normalize_programme_family('"Programm"') }}           as programme_family,

        {{ parse_number('"Beantragt"') }}                        as amount_requested_eur,
        {{ parse_number('"Bewilligt"') }}                        as amount_approved_eur,

        "Status"                                                 as status_raw,
        {{ normalize_funding_status('"Status"') }}               as funding_status,

        {{ parse_date('"Eingereicht am"') }}                     as submitted_date,
        {{ parse_date('"Entschieden am"') }}                     as decided_date

    from src
)

select * from base