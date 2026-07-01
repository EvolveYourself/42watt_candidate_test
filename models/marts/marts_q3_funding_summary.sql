/*
  Q3 - Funding Dashboard Numbers
  Approval rate	            80.8% of decided applications (72.4% overall including pending)
  Total approved funding	€378,020 across 21 approved applications
  Typical decision time	    54 days (median from submission to decision)
*/

with apps as (

    select *
    from {{ ref('int_funding_tracker') }}

),

funding_metrics as (

    select
        count(*) as n_applications,

        sum(case when funding_status = 'Approved' then 1 else 0 end) as n_approved,
        sum(case when funding_status = 'Rejected' then 1 else 0 end) as n_rejected,
        sum(case when funding_status = 'Pending'  then 1 else 0 end) as n_pending,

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

        sum(
            case
                when funding_status = 'Approved'
                 and amount_approved_eur is not null
                then 1
                else 0
            end
        ) as n_approved_with_amount,

        round(
            quantile_cont(
                case
                    when funding_status = 'Approved'
                    then decision_days
                end,
                0.5
            ),
            1
        ) as median_decision_days,

        round(
            avg(
                case
                    when funding_status = 'Approved'
                    then decision_days
                end
            ),
            1
        ) as avg_decision_days

    from apps

)

select *
from funding_metrics