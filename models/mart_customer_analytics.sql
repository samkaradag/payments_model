{{ config(
    materialized='table',
    tags=['marts', 'customer', 'analytics']
) }}

with dim_customers as (
    select * from {{ ref('dim_customers') }}
),

transactions as (
    select * from {{ ref('fct_transactions') }}
),

customer_analytics as (
    select
        c.customer_id,
        c.customer_type,
        c.kyc_status,
        c.email,
        c.created_at as customer_created_at,
        c.updated_at as customer_updated_at,
        c.total_transactions,
        c.completed_transactions,
        c.total_transaction_volume as lifetime_value,
        c.avg_transaction_amount,
        c.last_transaction_date,
        c.first_transaction_date,
        case
            when c.last_transaction_date < date_sub(current_date(), interval 90 day) then 'churned'
            when c.last_transaction_date < date_sub(current_date(), interval 30 day) then 'at_risk'
            when c.last_transaction_date >= date_sub(current_date(), interval 7 day) then 'active'
            else 'inactive'
        end as customer_status,
        case
            when c.total_transaction_volume > 100000 then 'high'
            when c.total_transaction_volume > 10000 then 'medium'
            else 'low'
        end as customer_segment,
        date_diff(current_date(), c.first_transaction_date, day) as customer_age_days,
        current_timestamp() as dbt_updated_at
    from dim_customers c
)

select * from customer_analytics