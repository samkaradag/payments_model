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
        _airbyte_extracted_at as extracted_at,
        row_number() over (partition by payment_method_id order by updated_at desc) as rn
    from {{ source('payments_raw', 'payment_methods') }}
    where _ab_cdc_deleted_at is null
)

select
    payment_method_id,
    customer_id,
    upper(trim(coalesce(method_type, 'UNKNOWN'))) as method_type,
    coalesce(is_default, false) as is_default,
    created_at,
    updated_at,
    extracted_at,
    current_timestamp() as dbt_loaded_at
from source_data
where rn = 1
    and payment_method_id is not null
    and customer_id is not null
    and method_type in ('CARD', 'BANK_TRANSFER', 'DIGITAL_WALLET', 'UNKNOWN')