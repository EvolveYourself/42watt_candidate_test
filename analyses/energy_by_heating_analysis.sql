-- Q2 Analysis: Energy consumption by heating type vs. 42 kWh/m2a target

select
    b.heating,

    count(*) as n_buildings,

    round(avg(b.consumption_kwh_m2a), 1) as avg_kwh_m2a,

    round(quantile_cont(b.consumption_kwh_m2a, 0.5), 1) as median_kwh_m2a,

    round(avg(b.consumption_kwh_m2a) - 42.0, 1) as avg_gap_to_42,

    round(avg(b.year_built)) as avg_year_built,

    round(
        100.0 * count(*) / sum(count(*)) over (),
        1
    ) as pct_of_buildings

from {{ ref('int_properties_tracker') }} b

group by b.heating

order by avg_kwh_m2a desc