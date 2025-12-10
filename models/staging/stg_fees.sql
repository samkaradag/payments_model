{{ config(
    materialized='view',
    tags=['staging', 'fees']
) }}

with source_data as (
    select
        fee_id,
        transaction_id,
        amount,
        fee_type,
        currency,
        created_at,
        _airbyte_extracted_at as extracted_at,
        row_number() over (partition by fee_id order by created_at desc) as rn
    from {{ source('payments_raw', 'fees') }}
)

select
    fee_id,
    transaction_id,
    cast(amount as numeric) as amount,
    upper(trim(coalesce(fee_type, 'STANDARD'))) as fee_type,
    upper(coalesce(currency, 'USD')) as currency,
    created_at,
    extracted_at,
    current_timestamp() as dbt_loaded_at
from source_data
where rn = 1
    and fee_id is not null
    and transaction_id is not null
    and amount > 0