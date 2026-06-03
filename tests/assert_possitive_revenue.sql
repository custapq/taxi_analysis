select
    unique_key,
    trip_total
from {{ ref('stg_taxi_trips') }}
where trip_total < 0