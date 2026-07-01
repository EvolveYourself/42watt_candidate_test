# FortyTwo Watt — dbt Project

## Architecture

```
seeds (CSV) → staging (views) → intermediate (views) → marts (tables) → analyses (queries)
```

- **Seeds:** Three raw spreadsheets (Zoho CRM leads, funding tracker, properties tracker).
- **Staging:** Renames German columns, normalises free-text via shared macros (`macros/normalization.sql`), parses numbers/dates.
- **Intermediate:** Deduplicates each source to one row per entity, flags suspect values, adds derived columns.
- **Marts:** Materialised tables answering each question (`marts_q1_sales_pipelines`, `marts_q2_energy_by_heating`, `marts_q3_funding_summary`).
- **Analyses:** The SQL logic behind each answer, runnable standalone.

All normalisation in shared macros; all dedup at the intermediate boundary where it's tested.

---

## Data Quality Decisions

**Fixed (normalised):**
- Lead source, deal stage, heating, building type — free-text mapped to canonical categories via macros
- Postcodes — stripped non-digits, zero-padded to 5 chars
- Numbers/dates — parsed from text with `parse_number`/`parse_date`

**Dropped (nulled):**
- Negative estimated values, living area ≤ 0, energy consumption > 1000 kWh/m²·a

**Flagged:**
- Year built < 1700 or in future → `year_built_is_suspect = true` (kept for review)
- Duplicate leads → `is_duplicate` flag, then filtered out

**Left alone:**
- Null email/phone — incomplete but valid
- "Unknown" categories — keeps totals consistent
- Small sample sizes per source — consumer decides the threshold

---

## What I Would Do With More Time

1. Join leads → properties → funding via `objekt_ref` for end-to-end analysis
2. Add time dimension (month cohorts for pipeline velocity)
3. Relationship tests between funding and properties on `objekt_ref`