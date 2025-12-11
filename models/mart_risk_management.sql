{{ config(
    materialized='table',
    tags=['marts', 'risk', 'management']
) }}

with dim_customers as (
    select * from {{ ref('dim_customers') }}
),

disputes as (
    select * from {{ ref('int_dispute_analysis') }}
),

refunds as (
    select * from {{ ref('int_refund_analysis') }}
),

risk_metrics as (
    select
        c.customer_id,
        c.customer_type,
        c.risk_profile,
        c.kyc_status,
        c.total_transactions,
        count(distinct d.dispute_id) as dispute_count,
        sum(d.dispute_amount) as total_dispute_amount,
        round(safe_divide(count(distinct d.dispute_id), c.total_transactions) * 100, 2) as dispute_rate,
        count(distinct r.refund_id) as refund_count,
        sum(r.refund_amount) as total_refund_amount,
        round(safe_divide(count(distinct r.refund_id), c.total_transactions) * 100, 2) as refund_rate,
        case
            when c.risk_profile = 'high' then 'high'
            when round(safe_divide(count(distinct d.dispute_id), c.total_transactions) * 100, 2) > 5 then 'high'
            when round(safe_divide(count(distinct d.dispute_id), c.total_transactions) * 100, 2) > 2 then 'medium'
            else 'low'
        end as calculated_risk_level,
        current_timestamp() as dbt_updated_at
    from dim_customers c
    left join disputes d on c.customer_id = d.debtor_customer_id
    left join refunds r on c.customer_id = r.debtor_customer_id
    group by
        c.customer_id,
        c.customer_type,
        c.risk_profile,
        c.kyc_status,
        c.total_transactions
)

select * from risk_metrics