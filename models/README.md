# models/

This is where your dbt models go. A common layout for an exercise this size:

- `models/staging/` — one cleaned and typed model per source (`stg_zoho_crm_leads`,
  `stg_properties_tracker`, `stg_funding_tracker`). Cast the raw text columns here,
  standardise messy values, and declare your `sources` / seed references.
- `models/marts/` — the business-facing models your answers are built on
  (e.g. a customer/deal mart and a property/energy mart).

Add an intermediate layer only if it earns its place. There is nothing magic about
these folder names — feel free to organise it the way you normally would.
