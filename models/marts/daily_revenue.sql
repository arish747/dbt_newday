{{ config(materialized='table') }}

{% set start='2025-01-01' %}
{% set end='2025-12-31' %}

with filtered as (
  {{ filter_by_date(ref('stg_sales_fact'), start, end) }}
)
select
  order_date,
  sum(order_amount) as daily_revenue,
  count(distinct order_id) as daily_orders
from filtered
group by 1
order by 1
