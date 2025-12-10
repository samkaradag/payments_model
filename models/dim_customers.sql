{{ config(
    materialized='table',
    tags=['mart', 'dimensions'],
    unique_id='customer_id'
) }}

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
    dbt_loaded_at,
    current_timestamp() as dbt_updated_at
from {{ ref('stg_customers') }}