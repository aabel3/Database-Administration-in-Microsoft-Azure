-- mariadb-nation-queries.sql
-- Task 1: queries run against the nation database in MariaDB.
-- Load the database first (your own copy of nation.sql):  source /home/<user>/nation.sql
-- Written by: Avraham Abel

-- 1. Show all tables in the nation database
SHOW TABLES FROM nation;

-- 2. Display country_id, name, area and population
USE nation;
SELECT countries.country_id, name, area, population
FROM countries
INNER JOIN country_stats ON countries.country_id = country_stats.country_id;

-- 3. Find the country with the largest area
SELECT name, area
FROM countries
WHERE area = (SELECT MAX(area) FROM countries);
