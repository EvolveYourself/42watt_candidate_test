{% macro parse_date(col) %}
  coalesce(
    -- Excel serial (pure 5 digits)
    case when regexp_full_match({{ _ns(col) }}, '\d{5}')
         then (date '1899-12-30' + try_cast({{ _ns(col) }} as integer))::timestamp end,
    -- ISO yyyy-mm-dd
    case when regexp_full_match({{ _ns(col) }}, '\d{4}-\d{1,2}-\d{1,2}')
         then try_strptime({{ _ns(col) }}, '%Y-%m-%d') end,
    -- dotted dd.mm.yyyy
    case when regexp_full_match({{ _ns(col) }}, '\d{1,2}\.\d{1,2}\.\d{4}')
         then try_strptime({{ _ns(col) }}, '%d.%m.%Y') end,
    -- dotted dd.mm.yy
    case when regexp_full_match({{ _ns(col) }}, '\d{1,2}\.\d{1,2}\.\d{2}')
         then try_strptime({{ _ns(col) }}, '%d.%m.%y') end,
    -- slashes: build an ISO string choosing day/month by the >12 rule (ambiguous -> DD/MM)
    case when regexp_full_match({{ _ns(col) }}, '\d{1,2}/\d{1,2}/\d{2,4}') then
      try_strptime(
        regexp_extract({{ _ns(col) }}, '^(\d{1,2})/(\d{1,2})/(\d{2,4})$', 3)
        || '-' || lpad(case
              when try_cast(regexp_extract({{ _ns(col) }}, '^(\d{1,2})/(\d{1,2})/(\d{2,4})$', 1) as int) > 12
                then regexp_extract({{ _ns(col) }}, '^(\d{1,2})/(\d{1,2})/(\d{2,4})$', 2)
              when try_cast(regexp_extract({{ _ns(col) }}, '^(\d{1,2})/(\d{1,2})/(\d{2,4})$', 2) as int) > 12
                then regexp_extract({{ _ns(col) }}, '^(\d{1,2})/(\d{1,2})/(\d{2,4})$', 1)
              else regexp_extract({{ _ns(col) }}, '^(\d{1,2})/(\d{1,2})/(\d{2,4})$', 2) end, 2, '0')
        || '-' || lpad(case
              when try_cast(regexp_extract({{ _ns(col) }}, '^(\d{1,2})/(\d{1,2})/(\d{2,4})$', 1) as int) > 12
                then regexp_extract({{ _ns(col) }}, '^(\d{1,2})/(\d{1,2})/(\d{2,4})$', 1)
              when try_cast(regexp_extract({{ _ns(col) }}, '^(\d{1,2})/(\d{1,2})/(\d{2,4})$', 2) as int) > 12
                then regexp_extract({{ _ns(col) }}, '^(\d{1,2})/(\d{1,2})/(\d{2,4})$', 2)
              else regexp_extract({{ _ns(col) }}, '^(\d{1,2})/(\d{1,2})/(\d{2,4})$', 1) end, 2, '0')
      , '%Y-%m-%d') end,
    -- month names (German already translated to English abbreviations)
    try_strptime({{ _month_en(col) }}, '%d. %b %Y'),
    try_strptime({{ _month_en(col) }}, '%d %b %Y'),
    try_strptime({{ _month_en(col) }}, '%b %d, %Y'),
    try_strptime({{ _month_en(col) }}, '%b %d %Y')
  )::date
{% endmacro %}


{% macro _ns(col) %}
  replace(lower(trim({{ col }})), ' ', '')
{% endmacro %}

{% macro _month_en(col) %}
  regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(
  regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(
  regexp_replace(regexp_replace(lower(trim({{ col }})),
    'januar','jan'),'februar','feb'),'märz','mar'),'april','apr'),'mai','may'),
    'juni','jun'),'juli','jul'),'august','aug'),'september','sep'),'oktober','oct'),
    'november','nov'),'dezember','dec')
{% endmacro %}
