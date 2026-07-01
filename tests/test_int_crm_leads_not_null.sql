-- Test that critical keys are never null 
select *
from {{ ref('int_crm_leads') }}
where lead_id is null
   or deal_stage is null
   or lead_source is null