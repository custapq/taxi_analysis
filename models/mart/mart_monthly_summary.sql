with trips as (
    select * from {{ ref('stg_taxi_trips') }}
),

summary as (
    select
        DATE_TRUNC(trip_start_timestamp, MONTH)   as month,

        -- Volume
        COUNT(*)                                   as total_trips,
        COUNT(DISTINCT taxi_id)                    as unique_taxis,

        -- Revenue
        ROUND(SUM(trip_total), 2)                  as total_revenue,
        ROUND(AVG(trip_total), 2)                  as avg_revenue_per_trip,

        -- Distance & Time
        ROUND(SUM(trip_miles), 2)                  as total_miles,
        ROUND(AVG(trip_miles), 2)                  as avg_miles,
        ROUND(AVG(trip_seconds) / 60, 2)           as avg_trip_minutes,

        -- Payment breakdown
        COUNTIF(payment_type = 'Credit Card')      as credit_card_trips,
        COUNTIF(payment_type = 'Cash')             as cash_trips,

        -- Tip metrics
        ROUND(SUM(tips), 2)                        as total_tips,
        ROUND(SAFE_DIVIDE(SUM(tips), SUM(fare)) * 100, 2) as overall_tip_rate_pct

    from trips
    group by 1
)

select * from summary
order by month desc