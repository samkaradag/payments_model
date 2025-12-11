{{ config(
    materialized='table',
    tags=['analytics', 'fact_table', 'transactions']
) }}

with transaction_summary as (
    select * from {{ ref('int_transaction_summary') }}
),

fact_transactions as (
    select
        transaction_id,
        reference,
        debtor_customer_id,
        creditor_customer_id,
        payment_method_id,
        method_type,
        amount as transaction_amount,
        total_fees as fee_amount,
        net_amount,
        currency,
        status,
        cast(created_at as date) as transaction_date,
        created_at as transaction_created_at,
        updated_at as transaction_updated_at,
        current_timestamp() as dbt_updated_at
    from transaction_summary
)

select * from fact_transactions