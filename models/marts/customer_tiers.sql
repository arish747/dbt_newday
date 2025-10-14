{{ config(materialized='table') }}

with agg as (
  select
    customer_id,
    coalesce(customer_name,'Unknown') as customer_name,
    sum(order_amount) as total_purchases,
    count(distinct order_id) as orders_count
  from {{ ref('stg_sales') }} s
  left join {{ ref('stg_customers') }} c using(customer_id)
  group by 1,2
)
select
  customer_id,
  customer_name,
  total_purchases,
  orders_count,
  case
    when total_purchases >= 1000 then 'High Value'
    when total_purchases >= 500 then 'Medium Value'
    else 'Low Value'
  end as customer_tier
from agg
order by total_purchases desc
