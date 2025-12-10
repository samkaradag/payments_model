{{ config(
    materialized='view',
    tags=['staging', 'refunds']
) }}

with source_data as (
    select
        refund_id,
        original_transaction_id,
        amount,
        reason,
        status,
        currency,
        created_at,
        updated_at,
        _airbyte_extracted_at as extracted_at,
        row_number() over (partition by refund_id order by updated_at desc) as rn
    from {{ source('payments_raw', 'refunds') }}
    where _ab_cdc_deleted_at is null
)

select
    refund_id,
    original_transaction_id,
    cast(amount as numeric) as amount,
    trim(coalesce(reason, 'NO_REASON')) as reason,
    upper(trim(coalesce(status, 'UNKNOWN'))) as status,
    upper(coalesce(currency, 'USD')) as currency,
    created_at,
    updated_at,
    extracted_at,
    current_timestamp() as dbt_loaded_at
from source_data
where rn = 1
    and refund_id is not null
    and original_transaction_id is not null
    and amount > 0
    and status in ('PENDING', 'COMPLETED', 'FAILED', 'CANCELLED', 'UNKNOWN')