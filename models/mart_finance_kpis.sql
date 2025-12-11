{{ config(
    materialized='table',
    tags=['marts', 'finance', 'kpis']
) }}

with daily_metrics as (
    select * from {{ ref('fct_daily_metrics') }}
),

finance_kpis as (
    select
        metric_date,
        transaction_count,
        completed_transactions,
        failed_transactions,
        round(safe_divide(completed_transactions, transaction_count) * 100, 2) as transaction_success_rate,
        total_transaction_volume,
        total_fees_collected,
        net_transaction_volume,
        avg_transaction_amount,
        round(safe_divide(total_fees_collected, total_transaction_volume) * 100, 2) as fee_percentage,
        refund_count,
        refund_amount,
        round(safe_divide(refund_count, transaction_count) * 100, 2) as refund_rate,
        round(safe_divide(refund_amount, total_transaction_volume) * 100, 2) as refund_percentage_of_volume,
        dispute_count,
        dispute_amount,
        round(safe_divide(dispute_count, transaction_count) * 100, 2) as dispute_rate,
        round(safe_divide(dispute_amount, total_transaction_volume) * 100, 2) as dispute_percentage_of_volume,
        current_timestamp() as dbt_updated_at
    from daily_metrics
)

select * from finance_kpis