{{ config(materialized='table') }}

with base as (
  select
    date_trunc(order_date, month) as month,
    coalesce(pc.category_name,'Unknown') as product_category,
    payment_method,
    order_amount,
    nullif(order_quantity,0) as order_quantity_nonzero
  from {{ ref('stg_sales_fact') }} s
  left join {{ ref('stg_products') }} p using(product_id)
  left join {{ ref('stg_product_category') }} pc using(product_category_id)
),
clean as (
  select
    month,
    product_category,
    coalesce(payment_method,'Unknown') as payment_method,
    order_amount
  from base
)
select
  month,
  product_category,
  payment_method,
  sum(order_amount) as revenue_by_method,
  sum(order_amount)/nullif(sum(sum(order_amount)) over (partition by month, product_category),0) as pct_of_category_revenue
from clean
group by 1,2,3
order by 1,2,3
