{{ config(materialized='view') }}

with 

sales_source as (
    select *
    from {{ ref('stg_sales_fact') }}
),

product as (
    select *
    from {{ ref('stg_product') }}
),

product_category as (
    select *
    from {{ ref('stg_product_category') }}
),

monthly as (
  select
    date_trunc(order_date, month) as month,
    coalesce(pc.category_name,'Unknown') as product_category,
    sum(order_amount) as revenue
  from sales_source s
  left join products p using(product_id)
  left join product_category pc using(product_category_id)
  group by 1,2
),

qtr as (
  select *,
    extract(quarter from month) as qtr,
    extract(year from month) as year
  from monthly
),
qtr_agg as (
  select
    product_category,
    year,
    qtr,
    sum(revenue) as qtr_revenue,
    lag(sum(revenue)) over (partition by product_category order by year,qtr) as prev_qtr_revenue
  from qtr
  group by 1,2,3
)
select
  *,
  safe_divide(qtr_revenue - prev_qtr_revenue, nullif(prev_qtr_revenue,0)) as qtr_growth_pct
from qtr_agg
order by product_category, year, qtr
