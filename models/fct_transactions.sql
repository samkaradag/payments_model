{{ config(
    materialized='table',
    tags=['mart', 'facts'],
    unique_id='transaction_id'
) }}

with transactions as (
    select
        transaction_id,
        reference,
        debtor_customer_id,
        creditor_customer_id,
        payment_method_id,
        cast(created_at as date) as transaction_date,
        status,
        amount as transaction_amount,
        currency,
        created_at as transaction_created_at,
        updated_at as transaction_updated_at
    from {{ ref('stg_transactions') }}
),

fees as (
    select
        transaction_id,
        sum(amount) as total_fees
    from {{ ref('stg_fees') }}
    group by transaction_id
),

refunds as (
    select
        original_transaction_id as transaction_id,
        sum(amount) as total_refunds
    from {{ ref('stg_refunds') }}
    group by original_transaction_id
),

disputes as (
    select
        transaction_id,
        count(*) as dispute_count,
        sum(amount) as total_dispute_amount
    from {{ ref('stg_disputes') }}
    group by transaction_id
),

combined as (
    select
        t.transaction_id,
        t.reference,
        t.debtor_customer_id,
        t.creditor_customer_id,
        t.payment_method_id,
        t.transaction_date,
        t.status,
        t.transaction_amount,
        coalesce(f.total_fees, 0) as fee_amount,
        t.transaction_amount - coalesce(f.total_fees, 0) as net_amount,
        coalesce(rf.total_refunds, 0) as refund_amount,
        coalesce(d.dispute_count, 0) as dispute_count,
        coalesce(d.total_dispute_amount, 0) as total_dispute_amount,
        t.currency,
        t.transaction_created_at,
        t.transaction_updated_at,
        current_timestamp() as dbt_updated_at
    from transactions t
    left join fees f on t.transaction_id = f.transaction_id
    left join refunds rf on t.transaction_id = rf.transaction_id
    left join disputes d on t.transaction_id = d.transaction_id
)

select * from combined