DROP TABLE IF EXISTS station_day;

DROP TABLE IF EXISTS city_day;

DROP TABLE IF EXISTS stations;

CREATE TABLE stations (
    `station_id` VARCHAR(20) PRIMARY KEY,
    `station_name` VARCHAR(50) NOT NULL,
    `city` VARCHAR(20) NOT NULL,
    `state` VARCHAR(20) NOT NULL,
    `status` VARCHAR(20)
);

CREATE TABLE `station_day` (
    `station_id` VARCHAR(20) NOT NULL,
    `record_date` DATE NOT NULL,
    `pm2_5` DECIMAL(10, 2),
    `pm10` DECIMAL(10, 2),
    `no` DECIMAL(10, 2),
    `no2` DECIMAL(10, 2),
    `nox` DECIMAL(10, 2),
    `nh3` DECIMAL(10, 2),
    `co` DECIMAL(10, 2),
    `so2` DECIMAL(10, 2),
    `o3` DECIMAL(10, 2),
    `benzene` DECIMAL(10, 2),
    `toluene` DECIMAL(10, 2),
    `xylene` DECIMAL(10, 2),
    `aqi` DECIMAL(10, 2),
    `aqi_bucket` VARCHAR(30),
    FOREIGN KEY (`station_id`) REFERENCES stations (`station_id`)
);

CREATE TABLE `city_day` (
    `city` VARCHAR(20) NOT NULL,
    `date` DATE NOT NULL,
    `pm2_5` DECIMAL(10, 2),
    `pm10` DECIMAL(10, 2),
    `no` DECIMAL(10, 2),
    `no2` DECIMAL(10, 2),
    `nox` DECIMAL(10, 2),
    `nh3` DECIMAL(10, 2),
    `co` DECIMAL(10, 2),
    `so2` DECIMAL(10, 2),
    `o3` DECIMAL(10, 2),
    `benzene` DECIMAL(10, 2),
    `toluene` DECIMAL(10, 2),
    `xylene` DECIMAL(10, 2),
    `aqi` DECIMAL(10, 3),
    `aqi_bucket` VARCHAR(20)
);

-- 4. Table Mein Naya Column Add Karein (Schema Evolution): ALTER TABLE use karke stations table mein ek audit column ingested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP add karein (taaki pata chale data kab load hua).

ALTER TABLE stations
ADD COLUMN ingested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP;

-- 5. CSVs Ko Sahi Order Mein Bulk Load Karein (Parent → Child): Pehle stations.csv, phir station_day.csv, aur aakhir mein city_day.csv load karein. Iske liye LOAD DATA LOCAL INFILE aur IGNORE 1 LINES ka use karein.
-- ▸ Production Trap (Dhyan Dein): Numeric columns ko @variables ke through map karein aur SET ke andar NULLIF(@pm2_5, '') lagayein, taaki khali (empty) text values ki wajah se Error 1366 na aaye.

SET GLOBAL local_infile = 1;
-- stations.csv (Parent table)
LOAD DATA LOCAL INFILE 'C:/Users/HimanshuG/Downloads/GITHUB/Github repos/India_AQI_SQL_Python_Project/data/dataset/stations.csv' INTO
TABLE stations FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES (
    station_id,
    station_name,
    city,
    state,
    status
);

-- station_day.csv (Child table)
DESCRIBE station_day;

LOAD DATA LOCAL INFILE 'C:/Users/HimanshuG/Downloads/GITHUB/Github repos/India_AQI_SQL_Python_Project/data/dataset/station_day.csv' INTO
TABLE station_day FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES (
    station_id,
    record_date,
    @pm2_5,
    @pm10,
    @no,
    @no2,
    @nox,
    @nh3,
    @co,
    @so2,
    @o3,
    @benzene,
    @toluene,
    @xylene,
    @aqi,
    aqi_bucket
)
SET
    pm2_5 = NULLIF(@pm2_5, ''),
    pm10 = NULLIF(@pm10, ''),
    no = NULLIF(@no, ''),
    no2 = NULLIF(@no2, ''),
    nox = NULLIF(@nox, ''),
    nh3 = NULLIF(@nh3, ''),
    co = NULLIF(@co, ''),
    so2 = NULLIF(@so2, ''),
    o3 = NULLIF(@o3, ''),
    benzene = NULLIF(@benzene, ''),
    toluene = NULLIF(@toluene, ''),
    xylene = NULLIF(@xylene, ''),
    aqi = NULLIF(@aqi, '');

-- city_day.csv
LOAD DATA LOCAL INFILE 'C:/Users/HimanshuG/Downloads/GITHUB/Github repos/India_AQI_SQL_Python_Project/data/dataset/city_day.csv' INTO
TABLE city_day FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES (
    city,
    date,
    @pm2_5,
    @pm10,
    @no,
    @no2,
    @nox,
    @nh3,
    @co,
    @so2,
    @o3,
    @benzene,
    @toluene,
    @xylene,
    @aqi,
    aqi_bucket
)
SET
    pm2_5 = NULLIF(@pm2_5, ''),
    pm10 = NULLIF(@pm10, ''),
    no = NULLIF(@no, ''),
    no2 = NULLIF(@no2, ''),
    nox = NULLIF(@nox, ''),
    nh3 = NULLIF(@nh3, ''),
    co = NULLIF(@co, ''),
    so2 = NULLIF(@so2, ''),
    o3 = NULLIF(@o3, ''),
    benzene = NULLIF(@benzene, ''),
    toluene = NULLIF(@toluene, ''),
    xylene = NULLIF(@xylene, ''),
    aqi = NULLIF(@aqi, '');

-- 6. Schema aur Row Counts Verify Karein: SHOW TABLES, DESCRIBE station_day, aur teeno tables par SELECT COUNT(*) chalakar confirm karein ki poora data sahi se load hua hai aur kuch bhi cut (truncate) nahi hua.

SHOW TABLES;

DESCRIBE station_day;

SELECT COUNT(*) FROM station_day;
-- 108036
DESCRIBE city_day;

SELECT count(*) FROM city_day;
-- 29531
DESCRIBE stations;

SELECT count(*) FROM stations;
-- 231

SHOW WARNINGS;