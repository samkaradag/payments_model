{{ config(
    materialized='table',
    tags=['analytics', 'dimension', 'customers']
) }}

with customers as (
    select * from {{ ref('stg_customers') }}
),

customer_metrics as (
    select * from {{ ref('int_customer_metrics') }}
),

dim_customers as (
    select
        c.customer_id,
        c.customer_type,
        c.kyc_status,
        c.risk_profile,
        c.email,
        c.phone_number,
        c.address,
        c.created_at,
        c.updated_at,
        cm.total_transactions,
        cm.completed_transactions,
        cm.failed_transactions,
        cm.total_transaction_volume,
        cm.avg_transaction_amount,
        cm.last_transaction_date,
        cm.first_transaction_date,
        current_timestamp() as dbt_updated_at
    from customers c
    left join customer_metrics cm on c.customer_id = cm.customer_id
)

select * from dim_customers