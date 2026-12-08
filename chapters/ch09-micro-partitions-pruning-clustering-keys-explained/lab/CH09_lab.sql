/* =====================================================================
   NB Data Academy | Snowflake Course | Chapter 09
   Micro-Partitions, Pruning & Clustering Keys
   File   : CH09_lab.sql
   Domain : IoT / Energy - VoltGrid Utilities (fictional), smart meters 2026
   Data   : SMART_METER_READINGS, 100,000,000 rows generated in SQL (synthetic)
   Cost   : about 0.5 credits (generation on Small for a few minutes)
   Run    : one statement at a time (Ctrl+Enter / Cmd+Return)
   ===================================================================== */

/* ---------------------------------------------------------------------
   STEP 1  Context and honest timings
   --------------------------------------------------------------------- */
USE ROLE SYSADMIN;
USE WAREHOUSE NBDA_LEARN_WH;
CREATE SCHEMA IF NOT EXISTS NBDA_COURSE.CH09_ENERGY
  COMMENT = 'Chapter 09 - VoltGrid smart meter readings, pruning and clustering';
USE SCHEMA NBDA_COURSE.CH09_ENERGY;
ALTER SESSION SET USE_CACHED_RESULT = FALSE;

/* ---------------------------------------------------------------------
   STEP 2  Generate 100 million readings, loaded in time order
   --------------------------------------------------------------------- */
ALTER WAREHOUSE NBDA_LEARN_WH SET WAREHOUSE_SIZE = 'SMALL';   -- faster generation

CREATE OR REPLACE TABLE SMART_METER_READINGS
  COMMENT = 'VoltGrid Utilities - synthetic smart meter readings, 2026'
AS
WITH g AS (SELECT SEQ8() AS n FROM TABLE(GENERATOR(ROWCOUNT => 100000000)))
SELECT
  'MTR' || LPAD(MOD(ABS(HASH(n, 91)), 200000) + 1, 6, '0')                      AS METER_ID,
  DATEADD(second, MOD(ABS(HASH(n, 92)), 31536000), '2026-01-01 00:00:00'::TIMESTAMP_NTZ) AS READING_TS,
  DECODE(MOD(ABS(HASH(MOD(ABS(HASH(n, 91)), 200000), 93)), 8),
         0,'NORTH', 1,'SOUTH', 2,'EAST', 3,'WEST', 4,'COAST', 5,'VALLEY', 6,'HILLS', 7,'METRO') AS REGION,
  ROUND(MOD(ABS(HASH(n, 94)), 400) / 100, 2)                                     AS KWH,
  220 + MOD(ABS(HASH(n, 95)), 21)                                                AS VOLTAGE,
  DECODE(MOD(ABS(HASH(n, 96)), 3), 0,'PEAK', 1,'OFF_PEAK', 2,'SHOULDER')         AS TARIFF_BAND
FROM g
ORDER BY READING_TS;                       -- time order = naturally clustered by READING_TS

ALTER WAREHOUSE NBDA_LEARN_WH SET WAREHOUSE_SIZE = 'XSMALL';  -- back to X-Small straight away

SELECT COUNT(*) AS readings, COUNT(DISTINCT METER_ID) AS meters FROM SMART_METER_READINGS;

/* ---------------------------------------------------------------------
   STEP 3  How the table is stored: size and clustering quality
   --------------------------------------------------------------------- */
SHOW TABLES LIKE 'SMART_METER_READINGS';        -- rows, bytes, cluster_by (empty)

SELECT SYSTEM$CLUSTERING_INFORMATION('SMART_METER_READINGS', '(READING_TS)') AS by_time;
SELECT SYSTEM$CLUSTERING_INFORMATION('SMART_METER_READINGS', '(METER_ID)')   AS by_meter;
-- Compare total_partition_count, average_overlaps and average_depth.

/* ---------------------------------------------------------------------
   STEP 4  Pruning on time: one day out of a year
   --------------------------------------------------------------------- */
SELECT REGION, ROUND(SUM(KWH), 1) AS kwh
FROM   SMART_METER_READINGS
WHERE  READING_TS >= '2026-07-15' AND READING_TS < '2026-07-16'
GROUP  BY REGION ORDER BY kwh DESC;
SET day_qid = LAST_QUERY_ID();

SELECT OPERATOR_STATISTICS:pruning:partitions_scanned::NUMBER AS partitions_scanned,
       OPERATOR_STATISTICS:pruning:partitions_total::NUMBER   AS partitions_total,
       ROUND(OPERATOR_STATISTICS:io:bytes_scanned::NUMBER / POWER(1024, 2), 1) AS mb_scanned
FROM   TABLE(GET_QUERY_OPERATOR_STATS($day_qid))
WHERE  OPERATOR_TYPE = 'TableScan';

/* ---------------------------------------------------------------------
   STEP 5  No pruning: one meter across the whole year
   --------------------------------------------------------------------- */
SELECT METER_ID, COUNT(*) AS readings, ROUND(SUM(KWH), 1) AS kwh
FROM   SMART_METER_READINGS
WHERE  METER_ID = 'MTR004242'
GROUP  BY METER_ID;
SET meter_qid = LAST_QUERY_ID();

SELECT OPERATOR_STATISTICS:pruning:partitions_scanned::NUMBER AS partitions_scanned,
       OPERATOR_STATISTICS:pruning:partitions_total::NUMBER   AS partitions_total,
       ROUND(OPERATOR_STATISTICS:io:bytes_scanned::NUMBER / POWER(1024, 2), 1) AS mb_scanned
FROM   TABLE(GET_QUERY_OPERATOR_STATS($meter_qid))
WHERE  OPERATOR_TYPE = 'TableScan';

/* ---------------------------------------------------------------------
   STEP 6  A copy laid out by meter, with a clustering key
   --------------------------------------------------------------------- */
CREATE OR REPLACE TABLE READINGS_JULY_BY_METER
  CLUSTER BY (METER_ID)
AS
SELECT * FROM SMART_METER_READINGS
WHERE  READING_TS >= '2026-07-01' AND READING_TS < '2026-08-01'
ORDER  BY METER_ID;                        -- sorted at creation: well clustered from day one

ALTER TABLE READINGS_JULY_BY_METER SUSPEND RECLUSTER;   -- no background clustering cost in this lab

SHOW TABLES LIKE 'READINGS_JULY_BY_METER';   -- cluster_by = LINEAR(METER_ID), automatic_clustering = OFF
SELECT SYSTEM$CLUSTERING_INFORMATION('READINGS_JULY_BY_METER') AS by_meter_key;

/* ---------------------------------------------------------------------
   STEP 7  The same meter question, now with pruning
   --------------------------------------------------------------------- */
SELECT METER_ID, COUNT(*) AS readings, ROUND(SUM(KWH), 1) AS kwh
FROM   READINGS_JULY_BY_METER
WHERE  METER_ID = 'MTR004242'
GROUP  BY METER_ID;
SET meter_key_qid = LAST_QUERY_ID();

SELECT OPERATOR_STATISTICS:pruning:partitions_scanned::NUMBER AS partitions_scanned,
       OPERATOR_STATISTICS:pruning:partitions_total::NUMBER   AS partitions_total
FROM   TABLE(GET_QUERY_OPERATOR_STATS($meter_key_qid))
WHERE  OPERATOR_TYPE = 'TableScan';

/* ---------------------------------------------------------------------
   STEP 8  Automatic clustering: switch, history and cost
   --------------------------------------------------------------------- */
ALTER TABLE READINGS_JULY_BY_METER RESUME RECLUSTER;    -- shown only
ALTER TABLE READINGS_JULY_BY_METER SUSPEND RECLUSTER;   -- and suspended again

SELECT * FROM TABLE(INFORMATION_SCHEMA.AUTOMATIC_CLUSTERING_HISTORY(
  DATE_RANGE_START => DATEADD('day', -7, CURRENT_TIMESTAMP()),
  TABLE_NAME       => 'NBDA_COURSE.CH09_ENERGY.READINGS_JULY_BY_METER'));
-- Empty here: we never let it run. On real tables this shows credits used per table.

/* ---------------------------------------------------------------------
   STEP 9  Clean-up
   --------------------------------------------------------------------- */
DROP TABLE IF EXISTS READINGS_JULY_BY_METER;
SHOW WAREHOUSES LIKE 'NBDA_LEARN_WH';       -- X-Small, auto_suspend 60
-- SMART_METER_READINGS is about a few GB. To free the storage later:
-- DROP SCHEMA IF EXISTS NBDA_COURSE.CH09_ENERGY;
