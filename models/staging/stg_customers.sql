{{ config(
    materialized='view',
    tags=['staging', 'customers']
) }}

with source_data as (
    select
        customer_id,
        email,
        phone_number,
        customer_type,
        kyc_status,
        risk_profile,
        address,
        created_at,
        updated_at,
        _airbyte_extracted_at as extracted_at
    from {{ source('payments_raw', 'customers') }}
    where _ab_cdc_deleted_at is null
)

select
    customer_id,
    email,
    phone_number,
    customer_type,
    kyc_status,
    risk_profile,
    address,
    created_at,
    updated_at,
    extracted_at,
    current_timestamp() as dbt_loaded_at
from source_data