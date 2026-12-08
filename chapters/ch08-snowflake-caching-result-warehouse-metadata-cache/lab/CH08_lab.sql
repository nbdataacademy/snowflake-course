/* =====================================================================
   NB Data Academy | Snowflake Course | Chapter 08
   Snowflake Caching: Result Cache, Warehouse Cache & Metadata Cache
   File   : CH08_lab.sql
   Domain : Airline - AeroVista Airlines (fictional), 2026 bookings
   Data   : FLIGHT_BOOKINGS, 20,000,000 rows generated in SQL (synthetic)
   Cost   : about 0.2 credits on X-Small
   Run    : one statement at a time (Ctrl+Enter / Cmd+Return)
   ===================================================================== */

/* ---------------------------------------------------------------------
   STEP 1  Context (result cache ON - that is the point of this chapter)
   --------------------------------------------------------------------- */
USE ROLE SYSADMIN;
USE WAREHOUSE NBDA_LEARN_WH;
CREATE SCHEMA IF NOT EXISTS NBDA_COURSE.CH08_AIRLINE
  COMMENT = 'Chapter 08 - AeroVista Airlines bookings and caching';
USE SCHEMA NBDA_COURSE.CH08_AIRLINE;
ALTER SESSION SET USE_CACHED_RESULT = TRUE;
SHOW PARAMETERS LIKE 'USE_CACHED_RESULT' IN SESSION;

/* ---------------------------------------------------------------------
   STEP 2  Generate 20 million flight bookings
   --------------------------------------------------------------------- */
CREATE OR REPLACE TABLE FLIGHT_BOOKINGS
  COMMENT = 'AeroVista Airlines - synthetic bookings for Chapter 08'
AS
WITH g AS (SELECT SEQ8() AS n FROM TABLE(GENERATOR(ROWCOUNT => 20000000))),
     a AS (SELECT ARRAY_CONSTRUCT('DEL','BOM','BLR','HYD','MAA','DXB','LHR','SIN','JFK','FRA') AS ap)
SELECT
  'BK' || LPAD(n + 1, 9, '0')                                                    AS BOOKING_ID,
  DATEADD(second, MOD(ABS(HASH(n, 81)), 31536000), '2026-01-01 00:00:00'::TIMESTAMP_NTZ) AS BOOKING_TS,
  'AV' || LPAD(MOD(ABS(HASH(n, 82)), 900) + 100, 4, '0')                        AS FLIGHT_NO,
  a.ap[MOD(ABS(HASH(n, 83)), 10)]::STRING                                        AS ORIGIN,
  a.ap[MOD(MOD(ABS(HASH(n, 83)), 10) + 1 + MOD(ABS(HASH(n, 84)), 9), 10)]::STRING AS DESTINATION,
  DECODE(MOD(ABS(HASH(n, 85)), 20), 0,'FIRST', 1,'BUSINESS', 2,'BUSINESS', 3,'PREMIUM', 4,'PREMIUM', 'ECONOMY') AS CABIN,
  ROUND(60 + MOD(ABS(HASH(n, 86)), 90000) / 100, 2)                              AS FARE_USD,
  DECODE(MOD(ABS(HASH(n, 87)), 4), 0,'NONE', 1,'SILVER', 2,'GOLD', 3,'PLATINUM') AS LOYALTY_TIER,
  DECODE(MOD(ABS(HASH(n, 88)), 3), 0,'WEBSITE', 1,'APP', 2,'TRAVEL_AGENT')       AS CHANNEL,
  DECODE(MOD(ABS(HASH(n, 89)), 25), 0,'CANCELLED', 'CONFIRMED')                  AS STATUS
FROM g, a;

SELECT ORIGIN, DESTINATION, CABIN, FARE_USD FROM FLIGHT_BOOKINGS LIMIT 5;

/* ---------------------------------------------------------------------
   STEP 3  Metadata cache: answers with no table scan
   --------------------------------------------------------------------- */
SELECT COUNT(*) AS bookings FROM FLIGHT_BOOKINGS;
SELECT MIN(BOOKING_TS) AS first_booking, MAX(BOOKING_TS) AS last_booking FROM FLIGHT_BOOKINGS;
-- Query Profile shows a single METADATA-BASED RESULT operator: no partitions scanned.

/* ---------------------------------------------------------------------
   STEP 4  Warehouse cache: cold run, then warm run (result cache OFF)
   --------------------------------------------------------------------- */
ALTER WAREHOUSE NBDA_LEARN_WH SUSPEND;   -- empties the local disk cache ('Invalid state' = already suspended, fine)
ALTER SESSION SET USE_CACHED_RESULT = FALSE;

SELECT ORIGIN, DESTINATION, COUNT(*) AS bookings, ROUND(SUM(FARE_USD), 0) AS revenue_usd
FROM   FLIGHT_BOOKINGS
WHERE  STATUS = 'CONFIRMED'
GROUP  BY 1, 2 ORDER BY revenue_usd DESC LIMIT 10;
SET cold_qid = LAST_QUERY_ID();

SELECT ORIGIN, DESTINATION, COUNT(*) AS bookings, ROUND(SUM(FARE_USD), 0) AS revenue_usd
FROM   FLIGHT_BOOKINGS
WHERE  STATUS = 'CONFIRMED'
GROUP  BY 1, 2 ORDER BY revenue_usd DESC LIMIT 10;
SET warm_qid = LAST_QUERY_ID();

SELECT 'cold' AS run, OPERATOR_STATISTICS:io:percentage_scanned_from_cache::FLOAT AS pct_from_cache,
       EXECUTION_TIME_BREAKDOWN:overall_percentage::FLOAT AS pct_of_query
FROM   TABLE(GET_QUERY_OPERATOR_STATS($cold_qid)) WHERE OPERATOR_TYPE = 'TableScan'
UNION ALL
SELECT 'warm', OPERATOR_STATISTICS:io:percentage_scanned_from_cache::FLOAT,
       EXECUTION_TIME_BREAKDOWN:overall_percentage::FLOAT
FROM   TABLE(GET_QUERY_OPERATOR_STATS($warm_qid)) WHERE OPERATOR_TYPE = 'TableScan';

/* ---------------------------------------------------------------------
   STEP 5  Result cache: the second identical query is free
   --------------------------------------------------------------------- */
ALTER SESSION SET USE_CACHED_RESULT = TRUE;

-- Dashboard tile: revenue by cabin and loyalty tier (run it twice)
SELECT CABIN, LOYALTY_TIER, COUNT(*) AS bookings, ROUND(AVG(FARE_USD), 2) AS avg_fare_usd
FROM   FLIGHT_BOOKINGS
WHERE  STATUS = 'CONFIRMED'
GROUP  BY CABIN, LOYALTY_TIER
ORDER  BY CABIN, LOYALTY_TIER;

SELECT CABIN, LOYALTY_TIER, COUNT(*) AS bookings, ROUND(AVG(FARE_USD), 2) AS avg_fare_usd
FROM   FLIGHT_BOOKINGS
WHERE  STATUS = 'CONFIRMED'
GROUP  BY CABIN, LOYALTY_TIER
ORDER  BY CABIN, LOYALTY_TIER;
-- Query Profile of the second run: QUERY RESULT REUSE. No warehouse time.

/* ---------------------------------------------------------------------
   STEP 6  When the result cache is NOT used
   --------------------------------------------------------------------- */
-- 6a  A different alias is a different query text: computed again
SELECT CABIN, LOYALTY_TIER, COUNT(*) AS bookings, ROUND(AVG(FARE_USD), 2) AS average_fare
FROM   FLIGHT_BOOKINGS
WHERE  STATUS = 'CONFIRMED'
GROUP  BY CABIN, LOYALTY_TIER
ORDER  BY CABIN, LOYALTY_TIER;

-- 6b  The data changed: one new booking invalidates cached results on this table
INSERT INTO FLIGHT_BOOKINGS
VALUES ('BK999999999', '2026-12-08 10:00:00', 'AV0777', 'DEL', 'LHR', 'BUSINESS', 1450.00, 'GOLD', 'APP', 'CONFIRMED');

SELECT CABIN, LOYALTY_TIER, COUNT(*) AS bookings, ROUND(AVG(FARE_USD), 2) AS avg_fare_usd
FROM   FLIGHT_BOOKINGS
WHERE  STATUS = 'CONFIRMED'
GROUP  BY CABIN, LOYALTY_TIER
ORDER  BY CABIN, LOYALTY_TIER;

-- 6c  Functions evaluated at run time are never reused
SELECT CURRENT_TIMESTAMP() AS asked_at, COUNT(*) AS bookings FROM FLIGHT_BOOKINGS WHERE CABIN = 'FIRST';

/* ---------------------------------------------------------------------
   STEP 7  RESULT_SCAN: query a previous result like a table
   --------------------------------------------------------------------- */
SELECT ORIGIN, COUNT(*) AS bookings
FROM   FLIGHT_BOOKINGS
WHERE  CABIN IN ('BUSINESS', 'FIRST')
GROUP  BY ORIGIN;

SELECT * FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()))
WHERE  "BOOKINGS" > 300000
ORDER  BY "BOOKINGS" DESC;

/* ---------------------------------------------------------------------
   STEP 8  Proof from query history
   --------------------------------------------------------------------- */
SELECT LEFT(QUERY_TEXT, 45)                 AS query_text,
       WAREHOUSE_NAME,
       ROUND(BYTES_SCANNED / POWER(1024, 2), 1) AS mb_scanned,
       TOTAL_ELAPSED_TIME                   AS elapsed_ms,
       EXECUTION_TIME                       AS execution_ms
FROM   TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT => 40))
WHERE  QUERY_TEXT ILIKE 'SELECT%FLIGHT_BOOKINGS%'
ORDER  BY START_TIME;

-- Account-wide (ACCOUNT_USAGE lags up to 45 minutes; run later as ACCOUNTADMIN):
-- SELECT QUERY_ID, LEFT(QUERY_TEXT, 45) AS q, PERCENTAGE_SCANNED_FROM_CACHE, BYTES_SCANNED, TOTAL_ELAPSED_TIME
-- FROM   SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
-- WHERE  QUERY_TEXT ILIKE '%FLIGHT_BOOKINGS%' AND START_TIME >= DATEADD(day, -1, CURRENT_TIMESTAMP())
-- ORDER  BY START_TIME;

/* ---------------------------------------------------------------------
   STEP 9  Clean-up
   --------------------------------------------------------------------- */
ALTER SESSION SET USE_CACHED_RESULT = TRUE;
ALTER WAREHOUSE NBDA_LEARN_WH SUSPEND;   -- 'Invalid state' = it already auto-suspended
-- Keep NBDA_COURSE and NBDA_LEARN_WH. To remove this chapter's data later:
-- DROP SCHEMA IF EXISTS NBDA_COURSE.CH08_AIRLINE;
