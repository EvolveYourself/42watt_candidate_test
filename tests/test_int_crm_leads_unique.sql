-- Test that lead_id is unique


select
    lead_id,
    count(*) as n
from {{ ref('int_crm_leads') }}
group by lead_id
having count(*) > 1