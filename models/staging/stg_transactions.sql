{{ config(
    materialized='view',
    tags=['staging', 'transactions']
) }}

with source_data as (
    select
        transaction_id,
        reference,
        amount,
        status,
        debtor_customer_id,
        creditor_customer_id,
        payment_method_id,
        currency,
        created_at,
        updated_at,
        _airbyte_extracted_at as extracted_at,
        row_number() over (partition by transaction_id order by updated_at desc) as rn
    from {{ source('payments_raw', 'transactions') }}
    where _ab_cdc_deleted_at is null
)

select
    transaction_id,
    reference,
    cast(amount as numeric) as amount,
    upper(trim(coalesce(status, 'UNKNOWN'))) as status,
    debtor_customer_id,
    creditor_customer_id,
    payment_method_id,
    upper(coalesce(currency, 'USD')) as currency,
    created_at,
    updated_at,
    extracted_at,
    current_timestamp() as dbt_loaded_at
from source_data
where rn = 1
    and transaction_id is not null
    and amount > 0
    and status in ('PENDING', 'COMPLETED', 'FAILED', 'CANCELLED', 'UNKNOWN')