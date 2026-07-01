with leads as (
    select *
    from {{ ref('int_crm_leads') }}
),

overall as (
    select
        'overall' as metric_type,
        null as dimension,

        count(*) as n_leads,

        sum(case when is_won then 1 else 0 end) as n_won,
        sum(case when is_lost then 1 else 0 end) as n_lost,
        sum(case when is_open then 1 else 0 end) as n_open,

        round(
            100.0 * sum(case when is_won then 1 else 0 end) / count(*),
            1
        ) as won_pct_of_all,

        round(
            100.0 * sum(case when is_won then 1 else 0 end)
            / nullif(
                sum(case when is_won then 1 else 0 end)
              + sum(case when is_lost then 1 else 0 end),
                0
            ),
            1
        ) as won_pct_of_closed

    from leads
),

by_source as (
    select
        'lead_source' as metric_type,
        lead_source as dimension,

        count(*) as n_leads,
        sum(case when is_won then 1 else 0 end) as n_won,

        round(
            100.0 * sum(case when is_won then 1 else 0 end) / count(*),
            1
        ) as won_rate_pct

    from leads
    group by lead_source
),

by_stage as (
    select
        'deal_stage' as metric_type,
        deal_stage as dimension,

        count(*) as n_leads,

        round(
            100.0 * count(*) / sum(count(*)) over (),
            1
        ) as pct_of_all

    from leads
    group by deal_stage
)

select * from overall
union all
select * from by_source
union all
select * from by_stage