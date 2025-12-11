{{ config(
    materialized='table',
    tags=['intermediate', 'dispute_analysis']
) }}

with disputes as (
    select * from {{ ref('stg_disputes') }}
),

transactions as (
    select * from {{ ref('stg_transactions') }}
),

dispute_analysis as (
    select
        d.dispute_id,
        d.transaction_id,
        t.debtor_customer_id,
        t.creditor_customer_id,
        d.amount as dispute_amount,
        t.amount as original_transaction_amount,
        round((d.amount / t.amount) * 100, 2) as dispute_percentage,
        d.currency,
        d.reason,
        d.status,
        d.created_at as dispute_created_at,
        d.updated_at as dispute_updated_at,
        t.created_at as original_transaction_date,
        date_diff(date(d.created_at), date(t.created_at), day) as days_to_dispute,
        current_timestamp() as analyzed_at
    from disputes d
    left join transactions t on d.transaction_id = t.transaction_id
)

select * from dispute_analysis