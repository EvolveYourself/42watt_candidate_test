{% macro parse_number(col) %}
  case
    when lower(trim({{ col }})) in (
      '', '-', 'tbd', 'n/a', 'k.a.', 'unbekannt',
      '?', 'offen', 'nan', 'null'
    )
      then null

    else try_cast(
      case
        when {{ _stripped(col) }} like '%.%'
         and {{ _stripped(col) }} like '%,%'
          then replace(replace({{ _stripped(col) }}, '.', ''), ',', '.')

        when {{ _stripped(col) }} like '%,%'
         and regexp_matches({{ _stripped(col) }}, '^-?\\d{1,3}(,\\d{3})+$')
          then replace({{ _stripped(col) }}, ',', '')

        when {{ _stripped(col) }} like '%,%'
          then replace({{ _stripped(col) }}, ',', '.')

        when regexp_matches({{ _stripped(col) }}, '^-?\\d{1,3}(\\.\\d{3})+$')
          then replace({{ _stripped(col) }}, '.', '')

        else {{ _stripped(col) }}
      end
      as double
    )
  end
{% endmacro %}


{% macro _stripped(col) %}
  regexp_replace(
    regexp_replace(
      lower(trim({{ col }})),
      '(ca\\.|approx\\.?|eur|€|qm|m²|m2|kwh.*|/.*|\\bm\\b)',
      '',
      'gi'
    ),
    '[^0-9.,-]',
    '',
    'g'
  )
{% endmacro %}