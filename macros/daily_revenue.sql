{% macro filter_by_date(table, start_date=None, end_date=None) -%}
  {%- set start = start_date if start_date is not none else '1970-01-01' -%}
  {%- set end = end_date if end_date is not none else '2999-12-31' -%}
  select * from {{ table }}
  where order_date between date('{{ start }}') and date('{{ end }}')
{%- endmacro %}
