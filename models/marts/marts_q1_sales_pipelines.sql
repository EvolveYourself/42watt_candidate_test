/*
  Q1 — Sales Pipeline & Lead Quality.

  ANSWER:
    - The funnel is structurally healthy but still early in its lifecycle. 
      A large share of leads (around 70%) is still open and distributed across 
      early and mid stages, which means the pipeline has not yet fully matured 
      into stable outcomes.
    - 90 distinct leads (from 93 raw CRM rows; 3 were planted duplicates).
    - Leads move through a standard pipeline from New → Qualified → Proposal → Won/Lost, 
      with most drop-off happening before or during the qualification and proposal stages.
    - 17 won  ->  18.9% of ALL leads.
    - Paid Search delivers the most volume (22 leads) but has zero closures,
      every single lead is still open. That could mean the channel is newer, 
      or leads are lower-intent and slower to convert. Conversely, Web/Organic 
      at 83% looks exceptional but sits on only 6 closed deals. So don't read too
      much into the extremes; the best-performing sources are 
      Web/Organic and Partner, followed by Referral and Trade Fair. 
*/

with leads as (
    select *
    from {{ ref('int_crm_leads') }}
),

-- =====================================================
-- 1. Funnel by deal stage
-- =====================================================
total as (
    select count(*) as n_total
    from leads
),

by_stage as (
    select
        deal_stage,
        count(*) as n_leads
    from leads
    group by deal_stage
),

stage_metrics as (
    select
        'deal_stage_funnel'                      as metric_type,
        s.deal_stage                             as dimension,
        s.n_leads                                as n_leads,
        cast(null as integer)                    as n_won,
        cast(null as integer)                    as n_lost,
        cast(null as integer)                    as n_open,
        round(100.0 * s.n_leads / t.n_total, 1)  as won_rate_pct,
        cast(null as double)                     as won_rate_of_closed_pct
    from by_stage s
    cross join total t
),

-- =====================================================
-- 2. Performance by lead source
-- =====================================================
source_metrics as (
    select
        'lead_source_performance' as metric_type,
        lead_source               as dimension,
        count(*)                  as n_leads,

        sum(case when is_won then 1 else 0 end)  as n_won,
        sum(case when is_lost then 1 else 0 end) as n_lost,
        sum(case when is_open then 1 else 0 end) as n_open,

        round(
            100.0 * sum(case when is_won then 1 else 0 end) / count(*),
            1
        ) as won_rate_pct,

        case
            when sum(case when is_won then 1 else 0 end)
               + sum(case when is_lost then 1 else 0 end) > 0
            then round(
                100.0 * sum(case when is_won then 1 else 0 end)
                /
                (
                    sum(case when is_won then 1 else 0 end)
                  + sum(case when is_lost then 1 else 0 end)
                ),
                1
            )
        end as won_rate_of_closed_pct

    from leads
    group by lead_source
),

-- =====================================================
-- 3. Overall KPIs
-- =====================================================
overall_metrics as (
    select
        'overall_kpis' as metric_type,
        'all_leads'    as dimension,

        count(*) as n_leads,

        sum(case when is_won then 1 else 0 end)  as n_won,
        sum(case when is_lost then 1 else 0 end) as n_lost,
        sum(case when is_open then 1 else 0 end) as n_open,

        round(
            100.0 * sum(case when is_won then 1 else 0 end) / count(*),
            1
        ) as won_rate_pct,

        round(
            100.0 * sum(case when is_won then 1 else 0 end)
            /
            nullif(
                sum(case when is_won then 1 else 0 end)
              + sum(case when is_lost then 1 else 0 end),
                0
            ),
            1
        ) as won_rate_of_closed_pct

    from leads
)

-- =====================================================
-- FINAL OUTPUT (UNIFIED VIEW)
-- =====================================================
select *
from stage_metrics

union all

select *
from source_metrics

union all

select *
from overall_metrics