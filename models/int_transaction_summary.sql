{{ config(
    materialized='table',
    tags=['intermediate', 'transaction_summary']
) }}

with transactions as (
    select * from {{ ref('stg_transactions') }}
),

payment_methods as (
    select * from {{ ref('stg_payment_methods') }}
),

fees as (
    select 
        transaction_id,
        sum(amount) as total_fees
    from {{ ref('stg_fees') }}
    group by transaction_id
),

transaction_enriched as (
    select
        t.transaction_id,
        t.reference,
        t.debtor_customer_id,
        t.creditor_customer_id,
        t.payment_method_id,
        pm.method_type,
        t.amount,
        coalesce(f.total_fees, 0) as total_fees,
        t.amount - coalesce(f.total_fees, 0) as net_amount,
        t.currency,
        t.status,
        t.created_at,
        t.updated_at,
        current_timestamp() as enriched_at
    from transactions t
    left join payment_methods pm on t.payment_method_id = pm.payment_method_id
    left join fees f on t.transaction_id = f.transaction_id
)

select * from transaction_enriched