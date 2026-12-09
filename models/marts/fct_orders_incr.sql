{{ config(
    materialized = 'incremental',
    unique_key   = 'order_id',
    incremental_strategy = 'merge',
    on_schema_change = 'append_new_columns'
) }}

select
    order_id,
    customer_id,
    product_id,
    ordered_at,
    amount,
    status,
    updated_at
from {{ source('shop', 'orders') }}

{% if is_incremental() %}

  -- 늦게 도착하는 데이터를 놓치지 않도록 3일을 겹쳐 가져온다
  where updated_at >= (
      select coalesce(max(updated_at), '1900-01-01'::timestamp)
             - interval '3 days'
      from {{ this }}
  )

{% endif %}
