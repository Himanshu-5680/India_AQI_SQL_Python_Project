Phase 3–4 (Fast-Track): Data Cleaning, Audit & Core EDA

File: mysql_scripts/02_cleaning_and_eda.sql.
Goal: Data ki quality check karna aur main pollution insights (KPIs) nikalna.

1. Coverage Audit: Check karein ki poore dataset mein kitni alag-alag (distinct) cities aur monitoring stations hain, aur city_day table mein sabse pehli (MIN) aur aakhiri (MAX) date kya hai.

SELECT DISTINCT (city), station_name FROM stations;

SELECT MIN(`date`) AS first_date, MAX(`date`) AS last_date
FROM city_day;


2. Missing AQI Health Check: Kaunsi 10 cities mein sabse zyada percentage missing (NULL) aqi values hain? Unhe sabse kharab se sabse acche ke order mein rank karein.

▸ SQL Focus: COUNT(*), SUM(CASE WHEN aqi IS NULL THEN 1 ELSE 0 END), GROUP BY, ORDER BY, LIMIT

SELECT
    city,
    COUNT(*) AS `total_days`,
    ROUND(
        (
            SUM(
                CASE
                    WHEN aqi is NULL THEN 1
                    ELSE 0
                END
            ) / count(*) * 100
        ),
        2
    ) AS `null_percentage(%)`
FROM city_day
GROUP BY
    city
ORDER BY `null_percentage(%)` DESC
LIMIT 10;

3. Blank Station Statuses Ko Sahi Karein: stations table mein jahan bhi status IS NULL ya blank hai, un sabhi rows ko 'Unknown' update kar dein. Update se pehle aur baad mein count zaroor verify karein.

SELECT * FROM stations;

SELECT count(status) AS Blank_rows
FROM stations
where
    status != 'Active';

UPDATE stations SET status = 'Unknown' WHERE status != 'Active';

SELECT count(status) AS Blank_rows
FROM stations
where
    status = 'Unknown';

4. Sensor Anomaly Check (Galat/Extreme Readings): city_day mein aise extreme sensor spikes dhoondhein jahan aqi > 1000 ya co > 50 ho. Pata lagayein ki ye kis city aur kis date ko dikhe.

SELECT city, `date`, aqi, co
FROM city_day
WHERE
    aqi > 1000
    AND co > 50;


5. Pattern & Range Filtering: Un sabhi stations ko dhoondhein jinke station_name mein 'Industrial' ya 'Airport' word aata hai, aur unki city aur status list karein.

▸ SQL Focus: LIKE, OR, ORDER BY

SELECT station_name, city, status
FROM stations
WHERE
    station_name LIKE '%Industrial%'
    OR station_name LIKE '%Airport%'
ORDER BY city DESC;

6. Top 5 Sabse Polluted Cities (2015–2020): Har city ka overall average aqi aur average pm2_5 calculate karein (NULL values ko chhod kar) aur top 5 sabse zyada polluted cities dikhayein.

select city, ROUND(AVG(aqi), 2) AS avg_aqi, ROUND(AVG(pm2_5), 2) as avg_pm2_5
FROM city_day
GROUP BY
    city
ORDER BY avg_aqi DESC
LIMIT 5;

SELECT * FROM city_day;

7. AQI Severity Distribution: Count karein ki kitne city-days har aqi_bucket (Good, Satisfactory, Moderate, Poor, Very Poor, Severe) mein aate hain, aur total valid days mein har bucket ka percentage share nikalein.

SELECT
    aqi_bucket,
    count(`date`) AS no_of_days,
    ROUND(
        (
            COUNT(aqi_bucket) / (
                SELECT count(*)
                FROM city_day
                WHERE
                    aqi_bucket IN (
                        'Good',
                        'Satisfactory',
                        'Moderate',
                        'Poor',
                        'Very Poor',
                        'Severe'
                    )
            ) * 100
        ),
        2
    ) as `days_percentage(%)`
FROM city_day
WHERE
    aqi_bucket IN (
        'Good',
        'Satisfactory',
        'Moderate',
        'Poor',
        'Very Poor',
        'Severe'
    )
GROUP BY
    aqi_bucket
ORDER BY no_of_days DESC;

8. Winter Smog vs. Monsoon Seasonality: Date functions ka use karke poore India mein Sardi (Winter: Nov–Jan) aur Baarish (Monsoon: Jul–Sep) ke average pm2_5 aur aqi ko compare karein.

SELECT MONTH(`date`) as `month`, AVG(aqi) as avg_aqi, AVG(pm2_5) avg_pm2_5
FROM city_day
WHERE
    MONTH(date) IN ('07', '08', '09')
GROUP BY
    MONTH(`date`);

SELECT MONTH(`date`) as `month`, AVG(aqi) as avg_aqi, AVG(pm2_5) avg_pm2_5
FROM city_day
WHERE
    MONTH(date) IN ('11', '12', '01')
GROUP BY
    MONTH(`date`);


9. COVID-19 Lockdown Ka Asar (2019 vs. 2020): Delhi, Mumbai, Bengaluru, Kolkata, aur Ahmedabad ke liye March–May 2019 aur March–May 2020 ke average aqi ko compare karein.

▸ SQL Focus: YEAR(), MONTH(), BETWEEN, conditional aggregation

SELECT
    city,
    ROUND(
        AVG(
            CASE
                WHEN YEAR(`date`) = 2019 THEN aqi
            END
        ),
        2
    ) as avg_aqi_2019,
    ROUND(
        AVG(
            CASE
                WHEN YEAR(`date`) = 2020 THEN aqi
            END
        ),
        2
    ) AS avg_aqi_2020
FROM city_day
WHERE
    city in (
        'Delhi',
        'Mumbai',
        'Bengaluru',
        'Kolkata',
        'Ahmedabad'
    )
    AND YEAR(`date`) BETWEEN 2019 AND 2020
    AND MONTH(`date`) BETWEEN 3 AND 5
GROUP BY
    city;

10. National Average Se Zyada Polluted Cities (Sub-Query): Ek nested sub-query use karke un sabhi cities ki list nikalein jinka 2019 ka average aqi poore India ke 2019 ke average aqi se zyada tha.

SELECT city, ROUND(AVG(aqi), 2) as `avg_aqi`
FROM city_day
WHERE
    YEAR(`date`) = 2019
GROUP BY
    city
HAVING
    avg_aqi > (
        SELECT ROUND(AVG(aqi), 2)
        FROM city_day
        WHERE
            YEAR(`date`) = 2019
    )
ORDER BY avg_aqi DESC;