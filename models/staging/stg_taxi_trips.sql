with source as (
    select * from {{ source('raw_taxi', 'taxi_trips') }}
),

deduplicated as (
    select *,
        ROW_NUMBER() OVER (
            PARTITION BY unique_key
            ORDER BY trip_start_timestamp DESC
        ) as row_num
    from source
    where
        trip_total is not null
        and trip_total > 0
        and trip_start_timestamp is not null
),

cleaned as (
    select
        unique_key,
        taxi_id,
        trip_start_timestamp,
        trip_end_timestamp,
        trip_seconds,
        trip_miles,
        fare,
        tips,
        tolls,
        extras,
        trip_total,
        payment_type,
        company,
        pickup_community_area,
        dropoff_community_area
    from deduplicated
    where row_num = 1
)

select * from cleaned