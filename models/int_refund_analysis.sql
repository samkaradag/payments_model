{{ config(
    materialized='table',
    tags=['intermediate', 'refund_analysis']
) }}

with refunds as (
    select * from {{ ref('stg_refunds') }}
),

transactions as (
    select * from {{ ref('stg_transactions') }}
),

refund_analysis as (
    select
        r.refund_id,
        r.transaction_id,
        t.debtor_customer_id,
        t.creditor_customer_id,
        r.amount as refund_amount,
        t.amount as original_transaction_amount,
        round((r.amount / t.amount) * 100, 2) as refund_percentage,
        r.currency,
        r.reason,
        r.status,
        r.created_at as refund_created_at,
        r.updated_at as refund_updated_at,
        t.created_at as original_transaction_date,
        date_diff(date(r.created_at), date(t.created_at), day) as days_to_refund,
        current_timestamp() as analyzed_at
    from refunds r
    left join transactions t on r.transaction_id = t.transaction_id
)

select * from refund_analysis