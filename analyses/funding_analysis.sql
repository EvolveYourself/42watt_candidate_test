-- Q3 Analysis: Funding performance — approval rates, amounts, decision time

select
    count(*) as n_applications,

    sum(case when funding_status = 'Approved' then 1 else 0 end) as n_approved,
    sum(case when funding_status = 'Rejected' then 1 else 0 end) as n_rejected,
    sum(case when funding_status = 'Pending' then 1 else 0 end) as n_pending,

    round(
        100.0 * sum(case when funding_status = 'Approved' then 1 else 0 end)
        / nullif(sum(case when funding_status in ('Approved','Rejected') then 1 else 0 end), 0),
        1
    ) as approval_rate_of_decided_pct,

    round(
        100.0 * sum(case when funding_status = 'Approved' then 1 else 0 end)
        / count(*),
        1
    ) as approval_rate_overall_pct,

    round(
        sum(
            case
                when funding_status = 'Approved'
                then amount_approved_eur
                else 0
            end
        )
    ) as total_approved_eur,

    round(
        quantile_cont(
            case
                when funding_status = 'Approved'
                then decision_days
            end,
            0.5
        ),
        1
    ) as median_decision_days

from {{ ref('int_funding_tracker') }}