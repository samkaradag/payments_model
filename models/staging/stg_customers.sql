{{ config(
    materialized='view',
    tags=['staging', 'customers']
) }}

with source_data as (
    select
        customer_id,
        email,
        phone_number,
        kyc_status,
        risk_profile,
        customer_type,
        address,
        created_at,
        updated_at,
        _airbyte_extracted_at as extracted_at,
        row_number() over (partition by customer_id order by updated_at desc) as rn
    from {{ source('payments_raw', 'customers') }}
    where _ab_cdc_deleted_at is null
)

select
    customer_id,
    trim(lower(email)) as email,
    trim(phone_number) as phone_number,
    coalesce(kyc_status, 'UNKNOWN') as kyc_status,
    coalesce(risk_profile, 'LOW') as risk_profile,
    coalesce(customer_type, 'INDIVIDUAL') as customer_type,
    address,
    created_at,
    updated_at,
    extracted_at,
    current_timestamp() as dbt_loaded_at
from source_data
where rn = 1
    and customer_id is not null