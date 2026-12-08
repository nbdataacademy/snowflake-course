/* =====================================================================
   NB Data Academy | Snowflake Course | Chapter 03
   Virtual Warehouses, T-Shirt Sizes & Scaling Policies
   File   : CH03_lab.sql
   Domain : Gaming - PixelForge Games, "Starfall Arena" launch weekend
   Data   : PLAYER_SESSIONS, 5,000,000 rows generated in SQL
   Cost   : about 0.3 credits (one short Medium run included)
   ===================================================================== */

/* STEP 1  Context ---------------------------------------------------- */
USE ROLE SYSADMIN;
USE WAREHOUSE NBDA_LEARN_WH;
CREATE SCHEMA IF NOT EXISTS NBDA_COURSE.CH03_GAMING
  COMMENT = 'Chapter 03 - PixelForge Games launch telemetry';
USE SCHEMA NBDA_COURSE.CH03_GAMING;
ALTER SESSION SET USE_CACHED_RESULT = FALSE;   -- honest timings, no result cache

/* STEP 2  Generate 5 million player sessions (72-hour launch weekend) */
CREATE OR REPLACE TABLE PLAYER_SESSIONS
  COMMENT = 'PixelForge - synthetic Starfall Arena sessions, launch weekend'
AS
WITH g AS (SELECT SEQ8() AS n FROM TABLE(GENERATOR(ROWCOUNT => 5000000)))
SELECT
  'S' || LPAD(n + 1, 8, '0')                                                   AS SESSION_ID,
  'P' || LPAD(MOD(ABS(HASH(n, 11)), 600000) + 1, 7, '0')                      AS PLAYER_ID,
  DATEADD(second, MOD(ABS(HASH(n, 12)), 259200), '2026-11-27 18:00:00'::TIMESTAMP_NTZ) AS SESSION_START,
  5 + MOD(ABS(HASH(n, 13)), 115)                                               AS SESSION_MINUTES,
  DECODE(MOD(ABS(HASH(n, 14)), 5), 0,'PC', 1,'PLAYSTATION', 2,'XBOX', 3,'SWITCH', 4,'MOBILE') AS PLATFORM,
  DECODE(MOD(ABS(HASH(n, 15)), 4), 0,'NA', 1,'EU', 2,'APAC', 3,'LATAM')        AS REGION,
  DECODE(MOD(ABS(HASH(n, 16)), 4), 0,'RANKED', 1,'CASUAL', 2,'BATTLE_ROYALE', 3,'TRAINING') AS GAME_MODE,
  1 + MOD(ABS(HASH(n, 17)), 8)                                                 AS MATCHES_PLAYED,
  IFF(MOD(ABS(HASH(n, 18)), 100) < 7,
      DECODE(MOD(ABS(HASH(n, 19)), 4), 0, 0.99, 1, 4.99, 2, 9.99, 3, 19.99), 0) AS PURCHASE_USD,
  1 + MOD(ABS(HASH(n, 20)), 60)                                                AS PLAYER_LEVEL
FROM g;

SELECT COUNT(*) AS sessions, COUNT(DISTINCT PLAYER_ID) AS players,
       MIN(SESSION_START) AS first_session, MAX(SESSION_START) AS last_session
FROM PLAYER_SESSIONS;

/* STEP 3  The economy report on X-Small ------------------------------ */
SHOW WAREHOUSES LIKE 'NBDA_LEARN_WH';     -- size = X-Small
-- Economy report: hourly revenue, payers and ARPPU per platform and region
SELECT DATE_TRUNC('hour', SESSION_START)                  AS hour,
       PLATFORM, REGION,
       COUNT(DISTINCT PLAYER_ID)                          AS active_players,
       COUNT(DISTINCT IFF(PURCHASE_USD > 0, PLAYER_ID, NULL)) AS payers,
       SUM(PURCHASE_USD)                                  AS revenue_usd,
       ROUND(SUM(PURCHASE_USD) / NULLIF(COUNT(DISTINCT IFF(PURCHASE_USD > 0, PLAYER_ID, NULL)), 0), 2) AS arppu_usd,
       RANK() OVER (PARTITION BY DATE_TRUNC('hour', SESSION_START) ORDER BY SUM(PURCHASE_USD) DESC) AS revenue_rank
FROM   PLAYER_SESSIONS
GROUP  BY 1, 2, 3
ORDER  BY 1, revenue_rank;
-- Note the duration in the results bar (or Query History).

/* STEP 4  Scale UP: same report on Medium ----------------------------- */
ALTER WAREHOUSE NBDA_LEARN_WH SET WAREHOUSE_SIZE = 'MEDIUM';
-- (re-run the STEP 3 report here, then compare durations)
SELECT DATE_TRUNC('hour', SESSION_START) AS hour, PLATFORM, REGION,
       COUNT(DISTINCT PLAYER_ID) AS active_players,
       COUNT(DISTINCT IFF(PURCHASE_USD > 0, PLAYER_ID, NULL)) AS payers,
       SUM(PURCHASE_USD) AS revenue_usd,
       ROUND(SUM(PURCHASE_USD) / NULLIF(COUNT(DISTINCT IFF(PURCHASE_USD > 0, PLAYER_ID, NULL)), 0), 2) AS arppu_usd,
       RANK() OVER (PARTITION BY DATE_TRUNC('hour', SESSION_START) ORDER BY SUM(PURCHASE_USD) DESC) AS revenue_rank
FROM   PLAYER_SESSIONS
GROUP  BY 1, 2, 3
ORDER  BY 1, revenue_rank;
ALTER WAREHOUSE NBDA_LEARN_WH SET WAREHOUSE_SIZE = 'XSMALL';   -- always size back down

-- Compare the two runs: elapsed time x credits per second
SELECT WAREHOUSE_SIZE, ROUND(TOTAL_ELAPSED_TIME / 1000, 1) AS seconds, START_TIME
FROM   TABLE(NBDA_COURSE.INFORMATION_SCHEMA.QUERY_HISTORY(RESULT_LIMIT => 20))
WHERE  QUERY_TEXT ILIKE '%arppu_usd%' AND EXECUTION_STATUS = 'SUCCESS'
ORDER  BY START_TIME DESC;

/* STEP 5  Scale OUT: the multi-cluster live-ops warehouse ------------- */
CREATE OR REPLACE WAREHOUSE PF_LIVEOPS_WH
  WAREHOUSE_SIZE      = 'SMALL'
  MIN_CLUSTER_COUNT   = 1
  MAX_CLUSTER_COUNT   = 4
  SCALING_POLICY      = 'STANDARD'
  AUTO_SUSPEND        = 300
  AUTO_RESUME         = TRUE
  INITIALLY_SUSPENDED = TRUE
  COMMENT = 'PixelForge live-ops dashboard - auto-scale 1 to 4';

SHOW WAREHOUSES LIKE 'PF_LIVEOPS_WH';  -- min_cluster_count, max_cluster_count, scaling_policy
-- Snowsight: Compute > Warehouses > PF_LIVEOPS_WH to see the same settings

/* STEP 6  Switch the scaling policy to ECONOMY (batch-style) ----------- */
ALTER WAREHOUSE PF_LIVEOPS_WH SET SCALING_POLICY = 'ECONOMY';
SHOW WAREHOUSES LIKE 'PF_LIVEOPS_WH';

-- Maximized mode for comparison (MIN = MAX): all clusters run together
ALTER WAREHOUSE PF_LIVEOPS_WH SET MIN_CLUSTER_COUNT = 2 MAX_CLUSTER_COUNT = 2;
SHOW WAREHOUSES LIKE 'PF_LIVEOPS_WH';
ALTER WAREHOUSE PF_LIVEOPS_WH SET MIN_CLUSTER_COUNT = 1 MAX_CLUSTER_COUNT = 4 SCALING_POLICY = 'STANDARD';

/* STEP 7  Optional: a Gen2 standard warehouse --------------------------
   Works only where Gen2 is available. If you get an error saying it is
   not supported in your region, skip this step.                        */
CREATE OR REPLACE WAREHOUSE PF_GEN2_DEMO_WH
  WAREHOUSE_SIZE = 'XSMALL' GENERATION = '2'
  AUTO_SUSPEND = 60 AUTO_RESUME = TRUE INITIALLY_SUSPENDED = TRUE;
SHOW WAREHOUSES LIKE 'PF_GEN2_DEMO_WH';   -- check the resource_constraint column

/* STEP 8  Credits per warehouse (ACCOUNT_USAGE lags up to 3 hours) ---- */
USE ROLE ACCOUNTADMIN;
SELECT WAREHOUSE_NAME, DATE_TRUNC('day', START_TIME) AS day,
       ROUND(SUM(CREDITS_USED), 4) AS credits
FROM   SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_METERING_HISTORY
WHERE  START_TIME >= DATEADD(day, -7, CURRENT_TIMESTAMP())
GROUP  BY 1, 2
ORDER  BY 2 DESC, 3 DESC;
USE ROLE SYSADMIN;

/* STEP 9  Clean-up ----------------------------------------------------- */
ALTER SESSION UNSET USE_CACHED_RESULT;
DROP WAREHOUSE IF EXISTS PF_LIVEOPS_WH;
DROP WAREHOUSE IF EXISTS PF_GEN2_DEMO_WH;
ALTER WAREHOUSE NBDA_LEARN_WH SUSPEND;   -- 'Invalid state' = already suspended, fine
