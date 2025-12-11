{{ config(
    materialized='table',
    tags=['marts', 'operational', 'metrics']
) }}

with payout_summary as (
    select * from {{ ref('int_payout_summary') }}
),

transactions as (
    select * from {{ ref('fct_transactions') }}
),

operational_metrics as (
    select
        cast(p.created_at as date) as metric_date,
        count(distinct p.payout_id) as payout_count,
        count(distinct case when p.status = 'completed' then p.payout_id end) as successful_payouts,
        count(distinct case when p.status = 'failed' then p.payout_id end) as failed_payouts,
        round(safe_divide(
            count(distinct case when p.status = 'completed' then p.payout_id end),
            count(distinct p.payout_id)
        ) * 100, 2) as payout_success_rate,
        sum(p.amount) as total_payout_amount,
        avg(p.processing_time_hours) as avg_processing_time_hours,
        max(p.processing_time_hours) as max_processing_time_hours,
        min(p.processing_time_hours) as min_processing_time_hours,
        count(distinct t.transaction_id) as transaction_count_in_period,
        sum(t.transaction_amount) as transaction_volume_in_period,
        current_timestamp() as dbt_updated_at
    from payout_summary p
    left join transactions t on cast(t.transaction_created_at as date) = cast(p.created_at as date)
    group by
        cast(p.created_at as date)
)

select * from operational_metrics