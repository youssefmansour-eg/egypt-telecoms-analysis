-- Egypt: internet and broadband access, 2005-2024
-- Youssef Mansour, December 2026
-- Database: egypt_telecoms.db (SQLite)
-- Source: World Bank World Development Indicators (ITU), downloaded 6 Dec 2026
-- Open the .db in DB Browser for SQLite (free), paste any query below, press Run.

-- Schema
--   connectivity(year, indicator, value)   175 rows, 2005-2024, one row per year per indicator
--   indicators(indicator, description, unit)

-- 1. Five-year period averages
SELECT
  CASE WHEN year BETWEEN 2005 AND 2009 THEN '2005-2009'
       WHEN year BETWEEN 2010 AND 2014 THEN '2010-2014'
       WHEN year BETWEEN 2015 AND 2019 THEN '2015-2019'
       ELSE '2020-2024' END AS period,
  ROUND(AVG(CASE WHEN indicator = 'internet_users_pct'       THEN value END), 1) AS internet_pct,
  ROUND(AVG(CASE WHEN indicator = 'fixed_broadband_per100'   THEN value END), 1) AS broadband_per100,
  ROUND(AVG(CASE WHEN indicator = 'mobile_per100'            THEN value END), 1) AS mobile_per100,
  ROUND(AVG(CASE WHEN indicator = 'people_online_millions'   THEN value END), 1) AS people_online_m
FROM connectivity
GROUP BY period
ORDER BY period;

-- 2. Change from 2005 to 2024, and average annual growth (CAGR)
SELECT
  indicator,
  ROUND(MAX(CASE WHEN year = 2005 THEN value END), 2) AS in_2005,
  ROUND(MAX(CASE WHEN year = 2024 THEN value END), 2) AS in_2024,
  ROUND(MAX(CASE WHEN year = 2024 THEN value END)
      - MAX(CASE WHEN year = 2005 THEN value END), 2) AS change,
  ROUND((POWER(MAX(CASE WHEN year = 2024 THEN value END)
             / MAX(CASE WHEN year = 2005 THEN value END), 1.0 / 19) - 1) * 100, 1) AS cagr_pct
FROM connectivity
WHERE indicator IN ('internet_users_pct', 'people_online_millions',
                    'fixed_broadband_per100', 'mobile_per100', 'fixed_telephone_per100')
GROUP BY indicator
ORDER BY cagr_pct DESC;

-- 3. Egypt against the world and the region, every year
SELECT
  year,
  ROUND(MAX(CASE WHEN indicator = 'internet_users_pct'  THEN value END), 1) AS egypt,
  ROUND(MAX(CASE WHEN indicator = 'world_internet_pct'  THEN value END), 1) AS world,
  ROUND(MAX(CASE WHEN indicator = 'internet_users_pct'  THEN value END)
      - MAX(CASE WHEN indicator = 'world_internet_pct'  THEN value END), 1) AS vs_world,
  ROUND(MAX(CASE WHEN indicator = 'region_internet_pct' THEN value END), 1) AS region,
  ROUND(MAX(CASE WHEN indicator = 'internet_users_pct'  THEN value END)
      - MAX(CASE WHEN indicator = 'region_internet_pct' THEN value END), 1) AS vs_region
FROM connectivity
GROUP BY year
ORDER BY year;

-- 4. The biggest one-year jumps in internet use
WITH y AS (
  SELECT year, value, LAG(value) OVER (ORDER BY year) AS previous
  FROM connectivity
  WHERE indicator = 'internet_users_pct'
)
SELECT year, ROUND(value, 1) AS internet_pct, ROUND(value - previous, 1) AS jump_pp
FROM y
WHERE previous IS NOT NULL
ORDER BY jump_pp DESC
LIMIT 3;

