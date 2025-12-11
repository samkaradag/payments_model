{{ config(
    materialized='view',
    tags=['staging', 'mandates']
) }}

with source_data as (
    select
        mandate_id,
        customer_id,
        payment_method_id,
        reference,
        status,
        created_at,
        updated_at,
        _airbyte_extracted_at as extracted_at
    from {{ source('payments_raw', 'mandates') }}
    where _ab_cdc_deleted_at is null
)

select
    mandate_id,
    customer_id,
    payment_method_id,
    reference,
    status,
    created_at,
    updated_at,
    extracted_at,
    current_timestamp() as dbt_loaded_at
from source_data