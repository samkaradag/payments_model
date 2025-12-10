{{ config(
    materialized='table',
    tags=['mart', 'dimensions']
) }}

with dates as (
    select
        cast(date_day as date) as date_day,
        extract(year from date_day) as year,
        extract(month from date_day) as month,
        extract(day from date_day) as day,
        extract(quarter from date_day) as quarter,
        extract(dayofweek from date_day) as day_of_week,
        extract(dayofyear from date_day) as day_of_year,
        extract(week from date_day) as week_of_year,
        format_date('%B', date_day) as month_name,
        format_date('%b', date_day) as month_name_short,
        format_date('%A', date_day) as day_name,
        format_date('%a', date_day) as day_name_short,
        'Q' || cast(extract(quarter from date_day) as string) as quarter_label,
        format_date('%Y-%m', date_day) as year_month,
        case when extract(dayofweek from date_day) in (1, 7) then false else true end as is_weekday,
        case when extract(dayofweek from date_day) in (1, 7) then true else false end as is_weekend,
        case when extract(day from date_day) = 1 then true else false end as is_first_day_of_month,
        case when extract(day from date_day) = extract(day from last_day_of_month(date_day)) then true else false end as is_last_day_of_month,
        case when cast(date_day as date) = current_date() then true else false end as is_today,
        case when cast(date_day as date) = date_sub(current_date(), interval 1 day) then true else false end as is_yesterday,
        current_timestamp() as dbt_updated_at
    from
        unnest(generate_date_array(
            date_sub(current_date(), interval 3 year),
            date_add(current_date(), interval 3 year)
        )) as date_day
)

select * from dates
order by date_day