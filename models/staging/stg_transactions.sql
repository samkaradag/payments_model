{{ config(
    materialized='view',
    tags=['staging', 'transactions']
) }}

with source_data as (
    select
        transaction_id,
        reference,
        debtor_customer_id,
        creditor_customer_id,
        payment_method_id,
        amount,
        currency,
        status,
        created_at,
        updated_at,
        _airbyte_extracted_at as extracted_at
    from {{ source('payments_raw', 'transactions') }}
    where _ab_cdc_deleted_at is null
)

select
    transaction_id,
    reference,
    debtor_customer_id,
    creditor_customer_id,
    payment_method_id,
    cast(amount as numeric) as amount,
    currency,
    status,
    created_at,
    updated_at,
    extracted_at,
    current_timestamp() as dbt_loaded_at
from source_data