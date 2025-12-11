{{ config(
    materialized='table',
    tags=['intermediate', 'payout_summary']
) }}

with payouts as (
    select * from {{ ref('stg_payouts') }}
),

payout_summary as (
    select
        payout_id,
        customer_id,
        amount,
        currency,
        status,
        created_at,
        scheduled_at,
        executed_at,
        case 
            when executed_at is not null then date_diff(date(executed_at), date(scheduled_at), hour)
            else null
        end as processing_time_hours,
        case
            when status = 'completed' then 'successful'
            when status = 'failed' then 'failed'
            when status = 'pending' then 'pending'
            else 'unknown'
        end as payout_status_category,
        current_timestamp() as summarized_at
    from payouts
)

select * from payout_summary