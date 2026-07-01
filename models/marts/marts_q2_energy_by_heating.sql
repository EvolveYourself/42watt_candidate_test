/*
  Q2- Energy Performance & Renovation Opportunity
  FortyTwo Watt's target is 42 kWh/m²·a. Only one heating category is 
  even close: heat pumps, at a median of 59 kWh/m²·a (gap of just ~13 to target). 
  Everything else is dramatically overshooting.

  The renovation opportunity is clearest in three segments:

  1.Oil-heated buildings (8 properties, avg 219 kWh/m²·a) — 
  These are 5× above target. They're from the early 1970s on average. 
  Every one is a high-impact conversion candidate. Switching from oil 
  to a heat pump could cut consumption by ~75%.

  2.Night-storage electric (6 properties, avg 210 kWh/m²·a) — 
  Nearly as bad as oil, and from even older stock (avg 1942). 
  These are often the least-insulated buildings in any portfolio. 
  They combine a heating-system swap with an envelope opportunity.

  3.Gas (22 properties, avg 176 kWh/m²·a) — 
  The largest segment at 36% of the portfolio. Individually less 
  extreme than oil, but because there are so many of them, the 
  aggregate energy savings potential here is the biggest single prize.

  District heating (132 kWh) and pellets (125 kWh) are mid-tier — 
  worth addressing but not the burning platform.
*/

with buildings as (

    select *
    from {{ ref('int_properties_tracker') }}

),

target as (

    select 42.0 as goal_kwh_m2a

),

by_heating as (

    select
        b.heating,

        count(*) as n_buildings,

        round(avg(b.consumption_kwh_m2a), 1) as avg_kwh_m2a,

        round(quantile_cont(b.consumption_kwh_m2a, 0.5), 1) as median_kwh_m2a,

        round(avg(b.consumption_kwh_m2a) - t.goal_kwh_m2a, 1) as avg_gap_to_42,

        round(avg(b.year_built)) as avg_year_built,

        round(
            100.0 * count(*) / sum(count(*)) over (),
            1
        ) as pct_of_buildings

    from buildings b
    cross join target t

    group by b.heating, t.goal_kwh_m2a

)

select *
from by_heating
order by avg_kwh_m2a desc