{{ config(materialized='table') }}

select
  order_id,
  customer_id,
  order_amount,
  discount_applied,
  shipping_cost,
  case
    when discount_applied > 0.3 then true
    when shipping_cost > 0.1*order_amount then true
    else false
  end as flagged_for_review,
  case
    when discount_applied > 0.3 then 'high_discount'
    when shipping_cost > 0.1*order_amount then 'high_shipping'
    else 'ok'
  end as flag_reason
from {{ ref('stg_sales_fact') }}
