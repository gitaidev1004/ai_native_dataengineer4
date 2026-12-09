{# 플랫폼마다 다른 문법을 한 곳에 숨긴다 #}

{% macro trunc_month(col) %}
  {%- if target.type == 'bigquery' -%}
    DATE_TRUNC({{ col }}, MONTH)
  {%- else -%}
    date_trunc('month', {{ col }})
  {%- endif -%}
{% endmacro %}


{% macro to_int(col) %}
  {%- if target.type == 'bigquery' -%}
    CAST({{ col }} AS INT64)
  {%- else -%}
    {{ col }}::int
  {%- endif -%}
{% endmacro %}
