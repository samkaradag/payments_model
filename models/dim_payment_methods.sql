{{ config(
    materialized='table',
    tags=['analytics', 'dimension', 'payment_methods']
) }}

with payment_methods as (
    select * from {{ ref('stg_payment_methods') }}
),

dim_payment_methods as (
    select
        payment_method_id,
        customer_id,
        method_type,
        is_default,
        created_at,
        updated_at,
        current_timestamp() as dbt_updated_at
    from payment_methods
)

select * from dim_payment_methods