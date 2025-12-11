{{ config(
    materialized='table',
    tags=['intermediate', 'customer_metrics']
) }}

with customers as (
    select * from {{ ref('stg_customers') }}
),

transactions as (
    select * from {{ ref('stg_transactions') }}
),

customer_transaction_metrics as (
    select
        c.customer_id,
        c.customer_type,
        c.kyc_status,
        c.risk_profile,
        count(distinct t.transaction_id) as total_transactions,
        count(distinct case when t.status = 'completed' then t.transaction_id end) as completed_transactions,
        count(distinct case when t.status = 'failed' then t.transaction_id end) as failed_transactions,
        sum(case when t.status = 'completed' then t.amount else 0 end) as total_transaction_volume,
        avg(case when t.status = 'completed' then t.amount else null end) as avg_transaction_amount,
        max(t.created_at) as last_transaction_date,
        min(t.created_at) as first_transaction_date,
        current_timestamp() as calculated_at
    from customers c
    left join transactions t on c.customer_id = t.debtor_customer_id
    group by
        c.customer_id,
        c.customer_type,
        c.kyc_status,
        c.risk_profile
)

select * from customer_transaction_metrics