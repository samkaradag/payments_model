{{ config(
    materialized='view',
    tags=['staging', 'payouts']
) }}

with source_data as (
    select
        payout_id,
        recipient_customer_id,
        amount,
        status,
        currency,
        created_at,
        scheduled_at,
        executed_at,
        _airbyte_extracted_at as extracted_at,
        row_number() over (partition by payout_id order by created_at desc) as rn
    from {{ source('payments_raw', 'payouts') }}
    where _ab_cdc_deleted_at is null
)

select
    payout_id,
    recipient_customer_id,
    cast(amount as numeric) as amount,
    upper(trim(coalesce(status, 'UNKNOWN'))) as status,
    upper(coalesce(currency, 'USD')) as currency,
    created_at,
    scheduled_at,
    executed_at,
    extracted_at,
    current_timestamp() as dbt_loaded_at
from source_data
where rn = 1
    and payout_id is not null
    and recipient_customer_id is not null
    and amount > 0
    and status in ('PENDING', 'SCHEDULED', 'PROCESSING', 'COMPLETED', 'FAILED', 'UNKNOWN')