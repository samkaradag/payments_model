{{ config(
    materialized='view',
    tags=['staging', 'fees']
) }}

with source_data as (
    select
        fee_id,
        transaction_id,
        amount,
        currency,
        fee_type,
        created_at,
        _airbyte_extracted_at as extracted_at
    from {{ source('payments_raw', 'fees') }}
    where _ab_cdc_deleted_at is null
)

select
    fee_id,
    transaction_id,
    cast(amount as numeric) as amount,
    currency,
    fee_type,
    created_at,
    extracted_at,
    current_timestamp() as dbt_loaded_at
from source_data