{% macro normalize_heating(col) %}
  {%- set c = 'lower(trim(' ~ col ~ '))' -%}
  case
    when {{ c }} is null or {{ c }} in ('', '?', 'k.a.', 'tbd', 'unbekannt') then 'Unknown'
    when {{ c }} like '%wärmepump%' or {{ c }} like '%waermepump%'
      or {{ c }} like '%warmepump%' or {{ c }} = 'wp' then 'Heat Pump'
    when {{ c }} like '%nachtspeicher%' or {{ c }} = 'nsp' then 'Night Storage'
    when {{ c }} like '%fern%' or {{ c }} = 'fw' then 'District Heating'
    when {{ c }} like '%pellet%' or {{ c }} like '%holz%' then 'Pellets/Wood'
    when {{ c }} like '%öl%' or {{ c }} like '%oel%' then 'Oil'
    when {{ c }} like '%gas%' then 'Gas'
    else 'Other'
  end
{% endmacro %}


{% macro normalize_postcode(column_name) %}

case
    when regexp_matches(regexp_replace({{ column_name }}, '[^0-9]', ''), '^\\d{4}$')
        then lpad(regexp_replace({{ column_name }}, '[^0-9]', ''), 5, '0')
    else nullif(regexp_replace({{ column_name }}, '[^0-9]', ''), '')
end

{% endmacro %}


{% macro normalize_lead_source(col) %}
  {%- set c = 'lower(trim(' ~ col ~ '))' -%}
  case
    when {{ c }} is null or {{ c }} in ('', '-', 'sonstiges', 'n/a', 'na') then 'Unknown'
    when {{ c }} like '%adwords%' or {{ c }} like '%google%' or {{ c }} = 'sea' then 'Paid Search'
    when {{ c }} like '%meta%' or {{ c }} = 'fb' or {{ c }} like '%facebook%'
      or {{ c }} like '%instagram%' then 'Paid Social'
    when {{ c }} like '%empf%' or {{ c }} like '%referral%'
      or {{ c }} like '%weiterempfehlung%' then 'Referral'
    when {{ c }} like '%messe%' or {{ c }} like '%fair%' then 'Trade Fair'
    when {{ c }} like '%kooperation%' or {{ c }} like '%partner%' or {{ c }} = 'obi' then 'Partner'
    when {{ c }} like '%web%' or {{ c }} like '%organic%' then 'Web/Organic'
    else 'Unknown'
  end
{% endmacro %}


{% macro normalize_deal_stage(col) %}
  {%- set c = 'lower(trim(' ~ col ~ '))' -%}
  case
    when {{ c }} in ('neu','new','lead','erstkontakt','contacted','kontaktiert') then 'New'
    when {{ c }} in ('qualifiziert','qualified','qual.','wiedervorlage') then 'Qualified'
    when {{ c }} in ('angebot','angebot versendet','proposal sent','proposal') then 'Proposal'
    when {{ c }} in ('gewonnen','abschluss','closed won','won') then 'Won'
    when {{ c }} in ('verloren','lost','closed lost','absage') then 'Lost'
    when {{ c }} in ('pausiert','hold','on hold') then 'On Hold'
    else 'Unknown'
  end
{% endmacro %}


{% macro deal_stage_order(canonical_col) %}
  case {{ canonical_col }}
    when 'New' then 1
    when 'Qualified' then 2
    when 'Proposal' then 3
    when 'Won' then 4
    when 'Lost' then 5
    when 'On Hold' then 6
    else 9
  end
{% endmacro %}


{% macro normalize_building_type(col) %}
  {%- set c = 'lower(trim(' ~ col ~ '))' -%}
  case
    when {{ c }} in ('efh','einfamilienhaus','1-fam-haus')
      or {{ c }} like '%single family%' then 'EFH (Single Family)'
    when {{ c }} in ('mfh','mehrfamilienhaus')
      or {{ c }} like '%multi family%'
      or {{ c }} like '%multi-family%' then 'MFH (Multi Family)'
    when {{ c }} in ('dhh','doppelhaus')
      or {{ c }} like '%doppelhaush%' then 'DHH (Semi-detached)'
    when {{ c }} in ('rh','reihenhaus')
      or {{ c }} like '%reihen%' then 'RH (Row House)'
    when {{ c }} in ('etw','eigentumswohnung','wohnung','apartment') then 'Apartment/Condo'
    else 'Other/Unknown'
  end
{% endmacro %}


{% macro normalize_property_status(col) %}
  {%- set c = 'lower(trim(' ~ col ~ '))' -%}
  case
    when {{ c }} like '%abgeschlossen%'
      or {{ c }} like '%completed%'
      or {{ c }} like '%fertig%' then 'Completed'
    when {{ c }} like '%on hold%'
      or {{ c }} like '%pausiert%' then 'On Hold'
    when {{ c }} in ('active','aktiv','laufend')
      or {{ c }} like '%bearbeitung%' then 'In Progress'
    else 'Unknown'
  end
{% endmacro %}


{% macro normalize_funding_status(col) %}
  {%- set c = 'lower(trim(' ~ col ~ '))' -%}
  case
    when {{ c }} in ('bewilligt','approved','genehmigt')
      or {{ c }} like '%auszahlung%'
      or {{ c }} = 'paid' then 'Approved'
    when {{ c }} in ('ablehnung','rejected','abgelehnt') then 'Rejected'
    when {{ c }} like '%bearbeitung%'
      or {{ c }} like '%prüfung%'
      or {{ c }} like '%pruefung%'
      or {{ c }} = 'under review' then 'Pending'
    else 'Unknown'
  end
{% endmacro %}


{% macro normalize_programme_family(col) %}
  {%- set c = 'lower(trim(' ~ col ~ '))' -%}
  case
    when {{ c }} like '%kfw%' then 'KfW'
    when {{ c }} like '%bafa%' then 'BAFA'
    when {{ c }} like '%isfp%'
      or {{ c }} like '%sanierungsfahrplan%'
      or {{ c }} like '%energieberatung%' then 'iSFP / Energieberatung'
    when {{ c }} like '%heizung%' then 'Heizungsförderung'
    when {{ c }} like '%beg%' then 'BEG (unspecified)'
    else 'Other/Unspecified'
  end
{% endmacro %}