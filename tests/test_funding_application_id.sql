-- Test that application_id is unique after deduplication in funding

select
    application_id,
    count(*) as n
from {{ ref('int_funding_tracker') }}
group by application_id
having count(*) > 1