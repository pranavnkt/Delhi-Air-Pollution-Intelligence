USE delhi_air_pollution;
SELECT DATABASE();
/*
====================================================
PROJECT: DELHI AIR POLLUTION INTELLIGENCE
DATABASE: delhi_air_pollution
YEAR: 2025

TOOLS:
- Python: Data cleaning and exploratory analysis
- MySQL: SQL analysis
- Power BI: Dashboard development

TABLES:
1. city_hourly
2. station_hourly

SQL ANALYSIS SECTIONS:
1. Data validation
2. City-level pollution trends
3. Monthly and seasonal analysis
4. Hourly pollution patterns
5. Station-level comparison
6. Key business insights
====================================================
*/

USE delhi_air_pollution;

/*
====================================================
SECTION 1: DATA VALIDATION
====================================================
*/

-- 1.1 Check available tables
SHOW TABLES;

-- 1.2 Check city-level records
SELECT COUNT(*) AS total_records
FROM city_hourly;

-- 1.3 Check station-level records
SELECT COUNT(*) AS total_records
FROM station_hourly;

/*
====================================================
SECTION 2: CITY-LEVEL POLLUTION ANALYSIS
====================================================
*/

-- 2.1 Overall pollution statistics for 2025

SELECT
    ROUND(AVG(city_average), 2) AS avg_pm25,
    ROUND(MAX(city_average), 2) AS highest_pm25,
    ROUND(MIN(city_average), 2) AS lowest_pm25
FROM city_hourly;

-- 2.2 Monthly average PM2.5 concentration

SELECT
    MONTH(hour_ending) AS month_number,
    MONTHNAME(hour_ending) AS month_name,
    ROUND(AVG(city_average), 2) AS avg_pm25
FROM city_hourly
GROUP BY
    MONTH(hour_ending),
    MONTHNAME(hour_ending)
ORDER BY
    month_number;
    
    -- 2.3 Rank months by average PM2.5

SELECT
    MONTHNAME(hour_ending) AS month_name,
    ROUND(AVG(city_average), 2) AS avg_pm25
FROM city_hourly
GROUP BY
    MONTH(hour_ending),
    MONTHNAME(hour_ending)
ORDER BY
    avg_pm25 DESC;
    
    -- 2.4 Seasonal average PM2.5 concentration

SELECT
    CASE
        WHEN MONTH(hour_ending) IN (11, 12, 1, 2)
            THEN 'Winter'
        WHEN MONTH(hour_ending) IN (3, 4, 5)
            THEN 'Summer'
        WHEN MONTH(hour_ending) IN (6, 7, 8, 9)
            THEN 'Monsoon'
        WHEN MONTH(hour_ending) = 10
            THEN 'Post-monsoon'
    END AS season,

    ROUND(AVG(city_average), 2) AS avg_pm25

FROM city_hourly

GROUP BY season

ORDER BY avg_pm25 DESC;

-- 2.5 Daily average PM2.5 concentration

SELECT
    DATE(hour_ending) AS pollution_date,
    ROUND(AVG(city_average), 2) AS daily_avg_pm25
FROM city_hourly
GROUP BY DATE(hour_ending)
ORDER BY daily_avg_pm25 DESC
LIMIT 10;

-- 2.6 Average PM2.5 by hour of day

SELECT
    HOUR(hour_ending) AS hour_of_day,
    ROUND(AVG(city_average), 2) AS avg_pm25
FROM city_hourly
GROUP BY HOUR(hour_ending)
ORDER BY hour_of_day;

/*
====================================================
SECTION 3: STATION-LEVEL POLLUTION ANALYSIS
====================================================
*/

-- 3.1 Annual average PM2.5 by monitoring station

SELECT
    station_name,
    ROUND(AVG(pm25), 2) AS avg_pm25
FROM station_hourly
GROUP BY station_name
ORDER BY avg_pm25 DESC;

-- 3.2 Reading coverage by monitoring station

SELECT
    station_name,
    COUNT(pm25) AS valid_readings,
    COUNT(*) AS total_records,
    ROUND(
        COUNT(pm25) * 100.0 / COUNT(*), 2
    ) AS coverage_percentage
FROM station_hourly
GROUP BY station_name
ORDER BY coverage_percentage DESC;


-- 3.3 Ten stations with the lowest annual average PM2.5

SELECT
    station_name,
    ROUND(AVG(pm25), 2) AS avg_pm25,
    COUNT(pm25) AS valid_readings
FROM station_hourly
GROUP BY station_name
ORDER BY avg_pm25 ASC
LIMIT 10;


-- 3.4 Difference between highest and lowest station averages

SELECT
    MAX(station_avg) AS highest_station_avg,
    MIN(station_avg) AS lowest_station_avg,
    ROUND(MAX(station_avg) - MIN(station_avg), 2)
        AS pollution_difference
FROM (
    SELECT
        station_name,
        AVG(pm25) AS station_avg
    FROM station_hourly
    GROUP BY station_name
) AS station_summary;


/*
====================================================
SECTION 4: DAY-OF-WEEK ANALYSIS
====================================================
*/

-- 4.1 Average PM2.5 by day of week

SELECT
    DAYNAME(hour_ending) AS day_name,
    ROUND(AVG(city_average), 2) AS avg_pm25
FROM city_hourly
GROUP BY
    DAYOFWEEK(hour_ending),
    DAYNAME(hour_ending)
ORDER BY
    DAYOFWEEK(hour_ending);
    
    -- 4.2 Weekday vs weekend pollution comparison

SELECT
    CASE
        WHEN DAYOFWEEK(hour_ending) IN (1, 7)
            THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,

    ROUND(AVG(city_average), 2) AS avg_pm25

FROM city_hourly

GROUP BY day_type;


/*
====================================================
SECTION 5: MONTH-OVER-MONTH ANALYSIS
====================================================
*/

-- 5.1 Month-over-month PM2.5 change

WITH monthly_data AS (
    SELECT
        MONTH(hour_ending) AS month_number,
        MONTHNAME(hour_ending) AS month_name,
        AVG(city_average) AS avg_pm25
    FROM city_hourly
    GROUP BY
        MONTH(hour_ending),
        MONTHNAME(hour_ending)
)

SELECT
    month_name,
    ROUND(avg_pm25, 2) AS avg_pm25,

    ROUND(
        LAG(avg_pm25) OVER (ORDER BY month_number),
        2
    ) AS previous_month_avg,

    ROUND(
        avg_pm25 - LAG(avg_pm25) OVER (ORDER BY month_number),
        2
    ) AS change_from_previous_month

FROM monthly_data
ORDER BY month_number;


-- 5.2 Month-over-month percentage change

WITH monthly_data AS (
    SELECT
        MONTH(hour_ending) AS month_number,
        MONTHNAME(hour_ending) AS month_name,
        AVG(city_average) AS avg_pm25
    FROM city_hourly
    GROUP BY
        MONTH(hour_ending),
        MONTHNAME(hour_ending)
),

monthly_comparison AS (
    SELECT
        month_number,
        month_name,
        avg_pm25,
        LAG(avg_pm25) OVER (
            ORDER BY month_number
        ) AS previous_month_avg
    FROM monthly_data
)

SELECT
    month_name,
    ROUND(avg_pm25, 2) AS avg_pm25,
    ROUND(previous_month_avg, 2) AS previous_month_avg,

    ROUND(
        (avg_pm25 - previous_month_avg)
        / previous_month_avg * 100,
        2
    ) AS percentage_change

FROM monthly_comparison
ORDER BY month_number;


/*
====================================================
SECTION 6: CUMULATIVE MONTHLY ANALYSIS
====================================================
*/

-- 6.1 Running monthly average

WITH monthly_data AS (
    SELECT
        MONTH(hour_ending) AS month_number,
        MONTHNAME(hour_ending) AS month_name,
        AVG(city_average) AS avg_pm25
    FROM city_hourly
    GROUP BY
        MONTH(hour_ending),
        MONTHNAME(hour_ending)
)

SELECT
    month_name,
    ROUND(avg_pm25, 2) AS monthly_avg,

    ROUND(
        AVG(avg_pm25) OVER (
            ORDER BY month_number
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ),
        2
    ) AS running_avg

FROM monthly_data
ORDER BY month_number;


/*
====================================================
SECTION 7: MONTHLY POLLUTION RANKING
====================================================
*/

-- 7.1 Rank months by average PM2.5

WITH monthly_data AS (
    SELECT
        MONTH(hour_ending) AS month_number,
        MONTHNAME(hour_ending) AS month_name,
        AVG(city_average) AS avg_pm25
    FROM city_hourly
    GROUP BY
        MONTH(hour_ending),
        MONTHNAME(hour_ending)
)

SELECT
    month_name,
    ROUND(avg_pm25, 2) AS avg_pm25,

    RANK() OVER (
        ORDER BY avg_pm25 DESC
    ) AS pollution_rank

FROM monthly_data
ORDER BY pollution_rank;


/*
====================================================
SECTION 8: STATION-LEVEL ANALYSIS
====================================================
*/

-- 8.1 Monthly average PM2.5 by station

SELECT
    station_name,
    MONTH(hour_ending) AS month_number,
    MONTHNAME(hour_ending) AS month_name,
    ROUND(AVG(pm25), 2) AS avg_pm25

FROM station_hourly

GROUP BY
    station_name,
    MONTH(hour_ending),
    MONTHNAME(hour_ending)

ORDER BY
    station_name,
    month_number;
    
    
    -- 8.2 Most polluted station in each month

WITH monthly_station_avg AS (
    SELECT
        station_name,
        MONTH(hour_ending) AS month_number,
        MONTHNAME(hour_ending) AS month_name,
        AVG(pm25) AS avg_pm25
    FROM station_hourly
    GROUP BY
        station_name,
        MONTH(hour_ending),
        MONTHNAME(hour_ending)
),

ranked_stations AS (
    SELECT
        station_name,
        month_number,
        month_name,
        avg_pm25,

        RANK() OVER (
            PARTITION BY month_number
            ORDER BY avg_pm25 DESC
        ) AS pollution_rank

    FROM monthly_station_avg
)

SELECT
    month_name,
    station_name,
    ROUND(avg_pm25, 2) AS avg_pm25
FROM ranked_stations
WHERE pollution_rank = 1
ORDER BY month_number;


-- 8.3 Stations appearing in the monthly top five

WITH monthly_station_avg AS (
    SELECT
        station_name,
        MONTH(hour_ending) AS month_number,
        AVG(pm25) AS avg_pm25
    FROM station_hourly
    GROUP BY
        station_name,
        MONTH(hour_ending)
),

ranked_stations AS (
    SELECT
        station_name,
        month_number,
        avg_pm25,

        RANK() OVER (
            PARTITION BY month_number
            ORDER BY avg_pm25 DESC
        ) AS pollution_rank

    FROM monthly_station_avg
)

SELECT
    station_name,
    COUNT(*) AS months_in_top_five
FROM ranked_stations
WHERE pollution_rank <= 5
GROUP BY station_name
ORDER BY months_in_top_five DESC, station_name;


-- 8.4 Seasonal average PM2.5 by station

SELECT
    station_name,

    ROUND(AVG(
        CASE
            WHEN MONTH(hour_ending) IN (11, 12, 1, 2)
            THEN pm25
        END
    ), 2) AS winter_avg,

    ROUND(AVG(
        CASE
            WHEN MONTH(hour_ending) IN (3, 4, 5)
            THEN pm25
        END
    ), 2) AS summer_avg,

    ROUND(AVG(
        CASE
            WHEN MONTH(hour_ending) IN (6, 7, 8, 9)
            THEN pm25
        END
    ), 2) AS monsoon_avg,

    ROUND(AVG(
        CASE
            WHEN MONTH(hour_ending) = 10
            THEN pm25
        END
    ), 2) AS post_monsoon_avg

FROM station_hourly

GROUP BY station_name

ORDER BY winter_avg DESC;



/*
====================================================
SECTION 9: UNUSUALLY POLLUTED DAYS
====================================================
*/

-- 9.1 Identify unusually polluted days

WITH daily_data AS (
    SELECT
        DATE(hour_ending) AS pollution_date,
        AVG(city_average) AS daily_avg
    FROM city_hourly
    GROUP BY DATE(hour_ending)
),

overall_stats AS (
    SELECT
        AVG(daily_avg) AS overall_avg,
        STDDEV_POP(daily_avg) AS daily_stddev
    FROM daily_data
)

SELECT
    pollution_date,
    ROUND(daily_avg, 2) AS daily_avg,
    ROUND(overall_avg, 2) AS overall_avg,
    ROUND(
        overall_avg + (2 * daily_stddev), 2
    ) AS unusual_pollution_threshold

FROM daily_data
CROSS JOIN overall_stats

WHERE daily_avg > overall_avg + (2 * daily_stddev)

ORDER BY daily_avg DESC;


-- 9.2 Compare daily pollution with monthly average

WITH daily_data AS (
    SELECT
        DATE(hour_ending) AS pollution_date,
        MONTH(hour_ending) AS month_number,
        AVG(city_average) AS daily_avg
    FROM city_hourly
    GROUP BY
        DATE(hour_ending),
        MONTH(hour_ending)
),

monthly_data AS (
    SELECT
        MONTH(hour_ending) AS month_number,
        AVG(city_average) AS monthly_avg
    FROM city_hourly
    GROUP BY MONTH(hour_ending)
)

SELECT
    d.pollution_date,
    ROUND(d.daily_avg, 2) AS daily_avg,
    ROUND(m.monthly_avg, 2) AS monthly_avg,

    ROUND(
        d.daily_avg - m.monthly_avg, 2
    ) AS difference_from_monthly_avg,

    ROUND(
        (d.daily_avg - m.monthly_avg)
        / m.monthly_avg * 100, 2
    ) AS percentage_above_monthly_avg

FROM daily_data d

JOIN monthly_data m
    ON d.month_number = m.month_number

WHERE d.daily_avg > m.monthly_avg

ORDER BY percentage_above_monthly_avg DESC
LIMIT 15;


-- 9.3 Winter vs monsoon pollution increase by station

SELECT
    station_name,

    ROUND(AVG(
        CASE
            WHEN MONTH(hour_ending) IN (11, 12, 1, 2)
            THEN pm25
        END
    ), 2) AS winter_avg,

    ROUND(AVG(
        CASE
            WHEN MONTH(hour_ending) IN (6, 7, 8, 9)
            THEN pm25
        END
    ), 2) AS monsoon_avg,

    ROUND(
        AVG(CASE
            WHEN MONTH(hour_ending) IN (11, 12, 1, 2)
            THEN pm25
        END)
        -
        AVG(CASE
            WHEN MONTH(hour_ending) IN (6, 7, 8, 9)
            THEN pm25
        END),
        2
    ) AS pollution_increase

FROM station_hourly

GROUP BY station_name

ORDER BY pollution_increase DESC;

-- Files to be Exported

SELECT
    MONTH(hour_ending) AS month_number,
    MONTHNAME(hour_ending) AS month_name,
    ROUND(AVG(city_average), 2) AS avg_pm25
FROM city_hourly
GROUP BY
    MONTH(hour_ending),
    MONTHNAME(hour_ending)
ORDER BY month_number;
---------------------------------------------------------
SELECT
    DATE(hour_ending) AS pollution_date,
    ROUND(AVG(city_average), 2) AS daily_avg_pm25
FROM city_hourly
GROUP BY DATE(hour_ending)
ORDER BY pollution_date;
---------------------------------------------------------- 
SELECT
    station_name,
    ROUND(AVG(pm25), 2) AS annual_avg_pm25,
    COUNT(pm25) AS valid_readings,
    ROUND(COUNT(pm25) * 100.0 / COUNT(*), 2) AS coverage_percentage
FROM station_hourly
GROUP BY station_name
ORDER BY annual_avg_pm25 DESC;
------------------------------------------------------------- 
SELECT
    station_name,
    MONTH(hour_ending) AS month_number,
    MONTHNAME(hour_ending) AS month_name,
    ROUND(AVG(pm25), 2) AS avg_pm25
FROM station_hourly
GROUP BY
    station_name,
    MONTH(hour_ending),
    MONTHNAME(hour_ending)
ORDER BY
    station_name,
    month_number;
    -------------------------------------------------------------
    SELECT
    station_name,

    ROUND(AVG(CASE
        WHEN MONTH(hour_ending) IN (11, 12, 1, 2)
        THEN pm25
    END), 2) AS winter_avg,

    ROUND(AVG(CASE
        WHEN MONTH(hour_ending) IN (3, 4, 5)
        THEN pm25
    END), 2) AS summer_avg,

    ROUND(AVG(CASE
        WHEN MONTH(hour_ending) IN (6, 7, 8, 9)
        THEN pm25
    END), 2) AS monsoon_avg,

    ROUND(AVG(CASE
        WHEN MONTH(hour_ending) = 10
        THEN pm25
    END), 2) AS post_monsoon_avg

FROM station_hourly
GROUP BY station_name
ORDER BY winter_avg DESC;