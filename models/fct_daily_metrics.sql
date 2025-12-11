{{ config(
    materialized='table',
    tags=['analytics', 'fact_table', 'daily_metrics']
) }}

with transactions as (
    select * from {{ ref('fct_transactions') }}
),

refunds as (
    select * from {{ ref('int_refund_analysis') }}
),

disputes as (
    select * from {{ ref('int_dispute_analysis') }}
),

daily_metrics as (
    select
        cast(t.transaction_date as date) as metric_date,
        count(distinct t.transaction_id) as transaction_count,
        count(distinct case when t.status = 'completed' then t.transaction_id end) as completed_transactions,
        count(distinct case when t.status = 'failed' then t.transaction_id end) as failed_transactions,
        sum(t.transaction_amount) as total_transaction_volume,
        sum(t.fee_amount) as total_fees_collected,
        sum(t.net_amount) as net_transaction_volume,
        avg(t.transaction_amount) as avg_transaction_amount,
        count(distinct t.debtor_customer_id) as unique_debtors,
        count(distinct t.creditor_customer_id) as unique_creditors,
        count(distinct r.refund_id) as refund_count,
        sum(r.refund_amount) as refund_amount,
        count(distinct d.dispute_id) as dispute_count,
        sum(d.dispute_amount) as dispute_amount,
        current_timestamp() as dbt_updated_at
    from transactions t
    left join refunds r on t.transaction_id = r.transaction_id
    left join disputes d on t.transaction_id = d.transaction_id
    group by
        cast(t.transaction_date as date)
)

select * from daily_metrics