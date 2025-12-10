{{ config(
    materialized='view',
    tags=['staging', 'disputes']
) }}

with source_data as (
    select
        dispute_id,
        transaction_id,
        amount,
        reason,
        status,
        currency,
        created_at,
        updated_at,
        _airbyte_extracted_at as extracted_at,
        row_number() over (partition by dispute_id order by updated_at desc) as rn
    from {{ source('payments_raw', 'disputes') }}
    where _ab_cdc_deleted_at is null
)

select
    dispute_id,
    transaction_id,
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
    and dispute_id is not null
    and transaction_id is not null
    and amount > 0
    and status in ('OPEN', 'RESOLVED', 'CLOSED', 'UNKNOWN')