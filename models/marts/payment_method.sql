{{ config(materialized='table') }}

with base as (
  select * from {{ ref('stg_sales_fact') }} where payment_method is not null
)
select
  payment_method,
  sum(order_amount) as total_revenue,
  safe_divide(sum(order_amount), count(distinct order_id)) as avg_order_value,
  count(distinct order_id) as num_orders,
  safe_divide(sum(order_amount), sum(sum(order_amount)) over ()) as pct_of_total_revenue
from base
group by 1
order by total_revenue desc
