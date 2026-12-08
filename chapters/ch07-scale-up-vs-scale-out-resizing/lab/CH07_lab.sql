/* =====================================================================
   NB Data Academy | Snowflake Course | Chapter 07
   Scale Up vs Scale Out: Resizing, Spilling, Multi-Cluster & Query Acceleration
   File   : CH07_lab.sql
   Domain : Telecom - SkyLink Mobile (fictional), November 2026 billing cycle
   Data   : CALL_DETAIL_RECORDS, 50,000,000 rows generated in SQL (synthetic)
   Cost   : about 0.5 credits (one short Medium run included)
   Run    : one statement at a time (Ctrl+Enter / Cmd+Return)
   ===================================================================== */

/* ---------------------------------------------------------------------
   STEP 1  Context and honest timings
   --------------------------------------------------------------------- */
USE ROLE SYSADMIN;
USE WAREHOUSE NBDA_LEARN_WH;
CREATE SCHEMA IF NOT EXISTS NBDA_COURSE.CH07_TELECOM
  COMMENT = 'Chapter 07 - SkyLink Mobile call detail records';
USE SCHEMA NBDA_COURSE.CH07_TELECOM;
ALTER SESSION SET USE_CACHED_RESULT = FALSE;   -- honest timings, no result cache

/* ---------------------------------------------------------------------
   STEP 2  Generate 50 million call detail records (one billing month)
   --------------------------------------------------------------------- */
CREATE OR REPLACE TABLE CALL_DETAIL_RECORDS
  COMMENT = 'SkyLink Mobile - synthetic call detail records, November 2026'
AS
WITH g AS (SELECT SEQ8() AS n FROM TABLE(GENERATOR(ROWCOUNT => 50000000)))
SELECT
  'CDR' || LPAD(n + 1, 10, '0')                                                  AS CDR_ID,
  'SUB' || LPAD(MOD(ABS(HASH(n, 71)), 2000000) + 1, 7, '0')                     AS SUBSCRIBER_ID,
  DATEADD(second, MOD(ABS(HASH(n, 72)), 2592000), '2026-11-01 00:00:00'::TIMESTAMP_NTZ) AS EVENT_TS,
  DECODE(MOD(ABS(HASH(n, 73)), 10), 0,'SMS', 1,'SMS', 2,'VOICE', 3,'VOICE', 4,'VOICE', 'DATA') AS EVENT_TYPE,
  MOD(ABS(HASH(n, 74)), 1800)                                                    AS DURATION_SEC,
  ROUND(MOD(ABS(HASH(n, 75)), 50000) / 100, 2)                                   AS DATA_MB,
  IFF(MOD(ABS(HASH(n, 76)), 50) = 0, TRUE, FALSE)                                AS IS_ROAMING,
  'TWR' || LPAD(MOD(ABS(HASH(n, 77)), 9000) + 1, 5, '0')                         AS CELL_TOWER_ID,
  DECODE(MOD(ABS(HASH(MOD(ABS(HASH(n, 71)), 2000000), 78)), 3), 0,'PREPAID', 1,'POSTPAID', 2,'BUSINESS') AS PLAN
FROM g;

SELECT COUNT(*) AS events, COUNT(DISTINCT SUBSCRIBER_ID) AS subscribers,
       MIN(EVENT_TS) AS first_event, MAX(EVENT_TS) AS last_event
FROM CALL_DETAIL_RECORDS;

/* ---------------------------------------------------------------------
   STEP 3  The billing run on X-Small (tagged billing_xs)
   --------------------------------------------------------------------- */
SHOW WAREHOUSES LIKE 'NBDA_LEARN_WH';            -- size = X-Small
ALTER SESSION SET QUERY_TAG = 'billing_xs';

CREATE OR REPLACE TABLE MONTHLY_BILL AS
WITH sub_usage AS (
  SELECT SUBSCRIBER_ID, PLAN,
         COUNT_IF(EVENT_TYPE = 'SMS')                         AS sms_count,
         SUM(IFF(EVENT_TYPE = 'VOICE', DURATION_SEC, 0)) / 60 AS voice_minutes,
         SUM(IFF(EVENT_TYPE = 'DATA', DATA_MB, 0)) / 1024     AS data_gb,
         COUNT_IF(IS_ROAMING)                                 AS roaming_events,
         COUNT(DISTINCT CELL_TOWER_ID)                        AS towers_used
  FROM   CALL_DETAIL_RECORDS
  GROUP  BY SUBSCRIBER_ID, PLAN
)
SELECT SUBSCRIBER_ID, PLAN, sms_count, ROUND(voice_minutes, 1) AS voice_minutes,
       ROUND(data_gb, 2) AS data_gb, roaming_events, towers_used,
       ROUND(DECODE(PLAN, 'PREPAID', 0, 'POSTPAID', 15, 'BUSINESS', 30)
             + sms_count * 0.02 + voice_minutes * 0.01
             + GREATEST(data_gb - 10, 0) * 2 + roaming_events * 0.5, 2) AS bill_usd,
       NTILE(100) OVER (ORDER BY data_gb) AS data_percentile
FROM   sub_usage;
SET xs_qid = LAST_QUERY_ID();                   -- remember this run's query ID

SELECT COUNT(*) AS bills, ROUND(SUM(bill_usd), 2) AS revenue_usd FROM MONTHLY_BILL;
ALTER SESSION UNSET QUERY_TAG;

/* ---------------------------------------------------------------------
   STEP 4  Scale UP to Medium and run the same billing (tagged billing_m)
   --------------------------------------------------------------------- */
ALTER WAREHOUSE NBDA_LEARN_WH SET WAREHOUSE_SIZE = 'MEDIUM';
ALTER SESSION SET QUERY_TAG = 'billing_m';

CREATE OR REPLACE TABLE MONTHLY_BILL AS
WITH sub_usage AS (
  SELECT SUBSCRIBER_ID, PLAN,
         COUNT_IF(EVENT_TYPE = 'SMS')                         AS sms_count,
         SUM(IFF(EVENT_TYPE = 'VOICE', DURATION_SEC, 0)) / 60 AS voice_minutes,
         SUM(IFF(EVENT_TYPE = 'DATA', DATA_MB, 0)) / 1024     AS data_gb,
         COUNT_IF(IS_ROAMING)                                 AS roaming_events,
         COUNT(DISTINCT CELL_TOWER_ID)                        AS towers_used
  FROM   CALL_DETAIL_RECORDS
  GROUP  BY SUBSCRIBER_ID, PLAN
)
SELECT SUBSCRIBER_ID, PLAN, sms_count, ROUND(voice_minutes, 1) AS voice_minutes,
       ROUND(data_gb, 2) AS data_gb, roaming_events, towers_used,
       ROUND(DECODE(PLAN, 'PREPAID', 0, 'POSTPAID', 15, 'BUSINESS', 30)
             + sms_count * 0.02 + voice_minutes * 0.01
             + GREATEST(data_gb - 10, 0) * 2 + roaming_events * 0.5, 2) AS bill_usd,
       NTILE(100) OVER (ORDER BY data_gb) AS data_percentile
FROM   sub_usage;
SET m_qid = LAST_QUERY_ID();

ALTER SESSION UNSET QUERY_TAG;
ALTER WAREHOUSE NBDA_LEARN_WH SET WAREHOUSE_SIZE = 'XSMALL';   -- scale back down straight away

/* ---------------------------------------------------------------------
   STEP 5  Compare: time, spilling and the credit maths
   --------------------------------------------------------------------- */
-- 5a  Time and approximate credits (INFORMATION_SCHEMA, no delay)
SELECT QUERY_TAG, WAREHOUSE_SIZE,
       ROUND(TOTAL_ELAPSED_TIME / 1000, 1)                   AS elapsed_s,
       ROUND(BYTES_SCANNED / POWER(1024, 3), 2)              AS gb_scanned,
       ROUND(TOTAL_ELAPSED_TIME / 1000 / 3600
             * DECODE(WAREHOUSE_SIZE, 'X-Small', 1, 'Small', 2, 'Medium', 4, 'Large', 8), 4) AS approx_credits
FROM   TABLE(INFORMATION_SCHEMA.QUERY_HISTORY(RESULT_LIMIT => 200))
WHERE  QUERY_ID IN ($xs_qid, $m_qid)
ORDER  BY START_TIME;
-- approx_credits ignores the 60-second minimum each time a warehouse resumes.

-- 5b  Spilling per run, from the operator statistics of each query
SELECT 'billing_xs' AS run,
       COALESCE(SUM(OPERATOR_STATISTICS:spilling:bytes_spilled_local_storage::NUMBER), 0)  AS spilled_local_bytes,
       COALESCE(SUM(OPERATOR_STATISTICS:spilling:bytes_spilled_remote_storage::NUMBER), 0) AS spilled_remote_bytes
FROM   TABLE(GET_QUERY_OPERATOR_STATS($xs_qid))
UNION ALL
SELECT 'billing_m',
       COALESCE(SUM(OPERATOR_STATISTICS:spilling:bytes_spilled_local_storage::NUMBER), 0),
       COALESCE(SUM(OPERATOR_STATISTICS:spilling:bytes_spilled_remote_storage::NUMBER), 0)
FROM   TABLE(GET_QUERY_OPERATOR_STATS($m_qid));

/* ---------------------------------------------------------------------
   STEP 6  Scale OUT: a multi-cluster warehouse for month-end dashboards
   --------------------------------------------------------------------- */
CREATE WAREHOUSE IF NOT EXISTS SKYLINK_BI_WH
  WAREHOUSE_SIZE = 'XSMALL'
  MIN_CLUSTER_COUNT = 1  MAX_CLUSTER_COUNT = 3      -- auto-scale mode
  SCALING_POLICY = 'STANDARD'
  AUTO_SUSPEND = 60  AUTO_RESUME = TRUE  INITIALLY_SUSPENDED = TRUE
  COMMENT = 'SkyLink - month-end billing dashboards';

SHOW WAREHOUSES LIKE 'SKYLINK_BI_WH';   -- min/max_cluster_count, started_clusters, scaling_policy

-- Maximized mode (MIN = MAX): all clusters start together. Shown, then reverted:
ALTER WAREHOUSE SKYLINK_BI_WH SET MIN_CLUSTER_COUNT = 3;
SHOW WAREHOUSES LIKE 'SKYLINK_BI_WH';
ALTER WAREHOUSE SKYLINK_BI_WH SET MIN_CLUSTER_COUNT = 1;

/* ---------------------------------------------------------------------
   STEP 7  Query Acceleration Service: help for the outlier queries
   --------------------------------------------------------------------- */
ALTER WAREHOUSE SKYLINK_BI_WH SET
  ENABLE_QUERY_ACCELERATION = TRUE
  QUERY_ACCELERATION_MAX_SCALE_FACTOR = 4;

SHOW WAREHOUSES LIKE 'SKYLINK_BI_WH';   -- enable_query_acceleration = true

SELECT PARSE_JSON(SYSTEM$ESTIMATE_QUERY_ACCELERATION($xs_qid)) AS qas_estimate;

/* ---------------------------------------------------------------------
   STEP 8  Clean-up
   --------------------------------------------------------------------- */
DROP WAREHOUSE IF EXISTS SKYLINK_BI_WH;
SHOW WAREHOUSES LIKE 'NBDA_LEARN_WH';   -- back to X-Small, auto_suspend 60
-- Keep NBDA_COURSE and NBDA_LEARN_WH. To remove this chapter's data later:
-- DROP SCHEMA IF EXISTS NBDA_COURSE.CH07_TELECOM;
