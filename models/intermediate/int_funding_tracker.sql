with src as (
    select * from {{ ref('stg_funding_tracker') }}
),

int_funding as (

    select
        application_id,
        reference_raw,
        objekt_ref,
        reference_type,
        programme_raw,
        programme_family,
        amount_requested_eur,
        amount_approved_eur,
        status_raw,
        funding_status,
        submitted_date,
        decided_date,

        date_diff('day', submitted_date, decided_date)          as decision_days,

        (
            row_number() over (
                partition by
                    reference_raw,
                    programme_raw,
                    amount_requested_eur,
                    status_raw,
                    submitted_date,
                    decided_date
                order by application_id
            ) > 1
        ) as is_duplicate

    from src
)

select *
from int_funding
where not is_duplicate