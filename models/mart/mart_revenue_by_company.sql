with trips as (
    select * from {{ ref('stg_taxi_trips') }}
),

monthly_revenue as (
    select
        DATE_TRUNC(trip_start_timestamp, MONTH)  as month,
        company,
        payment_type,

        -- Volume metrics
        COUNT(*)                                  as total_trips,

        -- Revenue metrics
        ROUND(SUM(fare), 2)                       as total_fare,
        ROUND(SUM(tips), 2)                       as total_tips,
        ROUND(SUM(trip_total), 2)                 as total_revenue,

        -- Average metrics
        ROUND(AVG(trip_total), 2)                 as avg_revenue_per_trip,
        ROUND(AVG(trip_miles), 2)                 as avg_miles_per_trip,
        ROUND(AVG(trip_seconds) / 60, 2)          as avg_minutes_per_trip,

        -- Tip rate
        ROUND(
            SAFE_DIVIDE(SUM(tips), SUM(fare)) * 100
        , 2)                                      as tip_rate_pct

    from trips
    where company is not null
    group by 1, 2, 3
)

select * from monthly_revenue
order by month desc, total_revenue desc