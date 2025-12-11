{{ config(
    materialized='table',
    tags=['analytics', 'dimension', 'transaction_status']
) }}

with status_values as (
    select 'completed' as status_code, 'Success' as status_name, 'successful' as status_category
    union all select 'failed', 'Failed', 'failed'
    union all select 'pending', 'Pending', 'pending'
    union all select 'cancelled', 'Cancelled', 'cancelled'
    union all select 'processing', 'Processing', 'pending'
    union all select 'reversed', 'Reversed', 'reversed'
),

dim_transaction_status as (
    select
        row_number() over (order by status_code) as status_key,
        status_code,
        status_name,
        status_category,
        current_timestamp() as dbt_updated_at
    from status_values
)

select * from dim_transaction_status