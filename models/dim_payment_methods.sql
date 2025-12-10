{{ config(
    materialized='table',
    tags=['mart', 'dimensions'],
    unique_id='payment_method_id'
) }}

select
    payment_method_id,
    customer_id,
    method_type,
    is_default,
    created_at,
    updated_at,
    dbt_loaded_at,
    current_timestamp() as dbt_updated_at
from {{ ref('stg_payment_methods') }}