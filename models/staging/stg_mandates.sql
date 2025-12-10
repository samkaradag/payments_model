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
        _airbyte_extracted_at as extracted_at,
        row_number() over (partition by mandate_id order by updated_at desc) as rn
    from {{ source('payments_raw', 'mandates') }}
    where _ab_cdc_deleted_at is null
)

select
    mandate_id,
    customer_id,
    payment_method_id,
    reference,
    upper(trim(coalesce(status, 'UNKNOWN'))) as status,
    created_at,
    updated_at,
    extracted_at,
    current_timestamp() as dbt_loaded_at
from source_data
where rn = 1
    and mandate_id is not null
    and customer_id is not null
    and payment_method_id is not null
    and status in ('ACTIVE', 'INACTIVE', 'CANCELLED', 'EXPIRED', 'UNKNOWN')