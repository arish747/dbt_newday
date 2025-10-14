{{ config(materialized='table') }}

with s as (
  select * from {{ ref('stg_sales_fact') }}
),
p as (
  select * from {{ ref('stg_products') }}
),
pc as (
  select * from {{ ref('stg_product_category') }}
)

select
  date_trunc(order_date, month) as month,
  coalesce(pc.category_name,'Unknown') as product_category,
  sum(order_amount) as total_revenue,
  count(distinct order_id) as num_orders
from s
left join p using(product_id)
left join pc using(product_category_id)
group by 1,2
order by 1,2
