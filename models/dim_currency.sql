{{ config(
    materialized='table',
    tags=['analytics', 'dimension', 'currency']
) }}

with distinct_currencies as (
    select distinct currency from {{ ref('stg_transactions') }}
    union all
    select distinct currency from {{ ref('stg_refunds') }}
    union all
    select distinct currency from {{ ref('stg_disputes') }}
    union all
    select distinct currency from {{ ref('stg_fees') }}
    union all
    select distinct currency from {{ ref('stg_payouts') }}
),

dim_currency as (
    select
        row_number() over (order by currency) as currency_key,
        currency as currency_code,
        case 
            when currency = 'USD' then 'United States Dollar'
            when currency = 'EUR' then 'Euro'
            when currency = 'GBP' then 'British Pound'
            when currency = 'JPY' then 'Japanese Yen'
            when currency = 'CAD' then 'Canadian Dollar'
            when currency = 'AUD' then 'Australian Dollar'
            else currency
        end as currency_name,
        current_timestamp() as dbt_updated_at
    from distinct_currencies
    where currency is not null
)

select * from dim_currency