{{ config(
    materialized='view',
    tags=['staging', 'payment_methods']
) }}

with source_data as (
    select
        payment_method_id,
        customer_id,
        method_type,
        is_default,
        created_at,
        updated_at,
        _airbyte_extracted_at as extracted_at
    from {{ source('payments_raw', 'payment_methods') }}
    where _ab_cdc_deleted_at is null
)

select
    payment_method_id,
    customer_id,
    method_type,
    cast(is_default as boolean) as is_default,
    created_at,
    updated_at,
    extracted_at,
    current_timestamp() as dbt_loaded_at
from source_data