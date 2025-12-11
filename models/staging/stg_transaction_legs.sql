{{ config(
    materialized='view',
    tags=['staging', 'transaction_legs']
) }}

with source_data as (
    select
        leg_id,
        transaction_id,
        amount,
        currency,
        direction,
        account,
        created_at,
        _airbyte_extracted_at as extracted_at
    from {{ source('payments_raw', 'transaction_legs') }}
    where _ab_cdc_deleted_at is null
)

select
    leg_id,
    transaction_id,
    cast(amount as numeric) as amount,
    currency,
    direction,
    account,
    created_at,
    extracted_at,
    current_timestamp() as dbt_loaded_at
from source_data