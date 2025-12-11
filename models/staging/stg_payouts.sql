{{ config(
    materialized='view',
    tags=['staging', 'payouts']
) }}

with source_data as (
    select
        payout_id,
        recipient_customer_id as customer_id,
        amount,
        currency,
        status,
        created_at,
        scheduled_at,
        executed_at,
        _airbyte_extracted_at as extracted_at
    from {{ source('payments_raw', 'payouts') }}
    where _ab_cdc_deleted_at is null
)

select
    payout_id,
    customer_id,
    cast(amount as numeric) as amount,
    currency,
    status,
    created_at,
    scheduled_at,
    executed_at,
    extracted_at,
    current_timestamp() as dbt_loaded_at
from source_data