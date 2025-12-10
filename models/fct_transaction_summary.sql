{{ config(
    materialized='table',
    tags=['mart', 'facts']
) }}

with daily_summary as (
    select
        transaction_date,
        debtor_customer_id,
        payment_method_id,
        status,
        currency,
        count(distinct transaction_id) as transaction_count,
        sum(transaction_amount) as total_transaction_amount,
        sum(fee_amount) as total_fees,
        sum(net_amount) as total_net_amount,
        sum(refund_amount) as total_refunds,
        sum(dispute_count) as total_disputes,
        avg(transaction_amount) as avg_transaction_amount,
        min(transaction_amount) as min_transaction_amount,
        max(transaction_amount) as max_transaction_amount,
        current_timestamp() as dbt_updated_at
    from {{ ref('fct_transactions') }}
    group by
        transaction_date,
        debtor_customer_id,
        payment_method_id,
        status,
        currency
)

select * from daily_summary
order by transaction_date desc, debtor_customer_id