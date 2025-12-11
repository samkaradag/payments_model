{{ config(
    materialized='view',
    tags=['staging', 'refunds']
) }}

with source_data as (
    select
        refund_id,
        original_transaction_id as transaction_id,
        amount,
        currency,
        reason,
        status,
        created_at,
        updated_at,
        _airbyte_extracted_at as extracted_at
    from {{ source('payments_raw', 'refunds') }}
    where _ab_cdc_deleted_at is null
)

select
    refund_id,
    transaction_id,
    cast(amount as numeric) as amount,
    currency,
    reason,
    status,
    created_at,
    updated_at,
    extracted_at,
    current_timestamp() as dbt_loaded_at
from source_data