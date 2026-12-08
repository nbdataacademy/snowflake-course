/* =====================================================================
   NB Data Academy | Snowflake Course | Chapter 06
   Performance Pillars & Workload Isolation with Dedicated Warehouses
   File   : CH06_lab.sql
   Domain : Retail e-commerce - UrbanCart (fictional), 2026 orders
   Data   : ORDERS, 10,000,000 rows generated in SQL (synthetic)
   Cost   : about 0.2 credits (X-Small and one short Small run)
   Run    : one statement at a time (Ctrl+Enter / Cmd+Return)
   ===================================================================== */

/* ---------------------------------------------------------------------
   STEP 1  Context and honest timings
   --------------------------------------------------------------------- */
USE ROLE SYSADMIN;
USE WAREHOUSE NBDA_LEARN_WH;
CREATE SCHEMA IF NOT EXISTS NBDA_COURSE.CH06_RETAIL
  COMMENT = 'Chapter 06 - UrbanCart orders and workload isolation';
USE SCHEMA NBDA_COURSE.CH06_RETAIL;
ALTER SESSION SET USE_CACHED_RESULT = FALSE;   -- honest timings, no result cache

/* ---------------------------------------------------------------------
   STEP 2  Generate 10 million UrbanCart orders (calendar year 2026)
   --------------------------------------------------------------------- */
CREATE OR REPLACE TABLE ORDERS
  COMMENT = 'UrbanCart - synthetic e-commerce orders for Chapter 06'
AS
WITH g AS (SELECT SEQ8() AS n FROM TABLE(GENERATOR(ROWCOUNT => 10000000)))
SELECT
  'O' || LPAD(n + 1, 9, '0')                                                    AS ORDER_ID,
  DATEADD(second, MOD(ABS(HASH(n, 61)), 31536000), '2026-01-01 00:00:00'::TIMESTAMP_NTZ) AS ORDER_TS,
  'C' || LPAD(MOD(ABS(HASH(n, 62)), 800000) + 1, 7, '0')                       AS CUSTOMER_ID,
  DECODE(MOD(ABS(HASH(n, 63)), 5), 0,'NORTH', 1,'SOUTH', 2,'EAST', 3,'WEST', 4,'CENTRAL') AS REGION,
  DECODE(MOD(ABS(HASH(n, 64)), 3), 0,'WEB', 1,'APP', 2,'MARKETPLACE')          AS CHANNEL,
  DECODE(MOD(ABS(HASH(n, 65)), 6), 0,'ELECTRONICS', 1,'FASHION', 2,'HOME',
                                   3,'GROCERY', 4,'BEAUTY', 5,'SPORTS')         AS CATEGORY,
  1 + MOD(ABS(HASH(n, 66)), 6)                                                  AS ITEMS,
  ROUND(4.99 + MOD(ABS(HASH(n, 67)), 49500) / 100, 2)                           AS ORDER_AMOUNT,
  DECODE(MOD(ABS(HASH(n, 68)), 20), 0,'CANCELLED', 1,'RETURNED', 'DELIVERED')   AS STATUS
FROM g;

SELECT COUNT(*) AS orders, COUNT(DISTINCT CUSTOMER_ID) AS customers,
       MIN(ORDER_TS) AS first_order, MAX(ORDER_TS) AS last_order
FROM ORDERS;

/* ---------------------------------------------------------------------
   STEP 3  One warehouse per workload: ETL, BI dashboards, ad hoc analysis
   --------------------------------------------------------------------- */
CREATE WAREHOUSE IF NOT EXISTS URBANCART_ETL_WH
  WAREHOUSE_SIZE = 'SMALL'  AUTO_SUSPEND = 60  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE
  COMMENT = 'UrbanCart - nightly loads and transformations';

CREATE WAREHOUSE IF NOT EXISTS URBANCART_BI_WH
  WAREHOUSE_SIZE = 'XSMALL'  MIN_CLUSTER_COUNT = 1  MAX_CLUSTER_COUNT = 2
  SCALING_POLICY = 'STANDARD'  AUTO_SUSPEND = 120  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE
  COMMENT = 'UrbanCart - executive and team dashboards';

CREATE WAREHOUSE IF NOT EXISTS URBANCART_ADHOC_WH
  WAREHOUSE_SIZE = 'XSMALL'  AUTO_SUSPEND = 60  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE
  COMMENT = 'UrbanCart - analysts exploring data';

SHOW WAREHOUSES LIKE 'URBANCART%';

/* ---------------------------------------------------------------------
   STEP 4  Guard rails: timeouts per warehouse
   --------------------------------------------------------------------- */
ALTER WAREHOUSE URBANCART_ADHOC_WH SET
  STATEMENT_TIMEOUT_IN_SECONDS        = 300    -- no ad hoc query runs longer than 5 minutes
  STATEMENT_QUEUED_TIMEOUT_IN_SECONDS = 120;   -- or waits in the queue longer than 2 minutes

ALTER WAREHOUSE URBANCART_ETL_WH SET STATEMENT_TIMEOUT_IN_SECONDS = 3600;

SHOW PARAMETERS LIKE 'STATEMENT%' IN WAREHOUSE URBANCART_ADHOC_WH;

/* ---------------------------------------------------------------------
   STEP 5  The ETL workload: build DAILY_SALES on its own warehouse
   --------------------------------------------------------------------- */
USE WAREHOUSE URBANCART_ETL_WH;
ALTER SESSION SET QUERY_TAG = 'urbancart_etl_nightly';

CREATE OR REPLACE TABLE DAILY_SALES AS
SELECT TO_DATE(ORDER_TS)                 AS SALES_DATE,
       REGION, CHANNEL, CATEGORY,
       COUNT(*)                          AS ORDERS,
       SUM(ITEMS)                        AS ITEMS_SOLD,
       SUM(IFF(STATUS = 'DELIVERED', ORDER_AMOUNT, 0)) AS NET_REVENUE
FROM   ORDERS
GROUP  BY 1, 2, 3, 4;

SELECT COUNT(*) AS daily_rows FROM DAILY_SALES;    -- 365 days x 5 x 3 x 6 = 32,850

/* ---------------------------------------------------------------------
   STEP 6  Isolate the teams: roles that can use only their warehouses
   --------------------------------------------------------------------- */
USE ROLE USERADMIN;
CREATE ROLE IF NOT EXISTS URBANCART_ANALYST COMMENT = 'Chapter 06 - analysts and dashboards';
GRANT ROLE URBANCART_ANALYST TO ROLE SYSADMIN;
SET me = CURRENT_USER();
GRANT ROLE URBANCART_ANALYST TO USER IDENTIFIER($me);

USE ROLE SYSADMIN;
GRANT USAGE ON WAREHOUSE URBANCART_BI_WH    TO ROLE URBANCART_ANALYST;
GRANT USAGE ON WAREHOUSE URBANCART_ADHOC_WH TO ROLE URBANCART_ANALYST;
GRANT USAGE ON DATABASE NBDA_COURSE              TO ROLE URBANCART_ANALYST;
GRANT USAGE ON SCHEMA   NBDA_COURSE.CH06_RETAIL  TO ROLE URBANCART_ANALYST;
GRANT SELECT ON ALL TABLES IN SCHEMA NBDA_COURSE.CH06_RETAIL TO ROLE URBANCART_ANALYST;

SHOW GRANTS ON WAREHOUSE URBANCART_BI_WH;

USE ROLE URBANCART_ANALYST;
USE WAREHOUSE URBANCART_ETL_WH;     -- expected error: object does not exist or not authorized
USE WAREHOUSE URBANCART_BI_WH;      -- works

/* ---------------------------------------------------------------------
   STEP 7  The BI and ad hoc workloads, each tagged
   --------------------------------------------------------------------- */
ALTER SESSION SET QUERY_TAG = 'urbancart_exec_dashboard';
SELECT DATE_TRUNC('month', SALES_DATE) AS month, REGION,
       SUM(ORDERS) AS orders, SUM(NET_REVENUE) AS net_revenue
FROM   NBDA_COURSE.CH06_RETAIL.DAILY_SALES
GROUP  BY 1, 2
ORDER  BY 1, 2;

USE WAREHOUSE URBANCART_ADHOC_WH;
ALTER SESSION SET QUERY_TAG = 'urbancart_analyst_adhoc';
SELECT CUSTOMER_ID, COUNT(*) AS orders, SUM(ORDER_AMOUNT) AS lifetime_value
FROM   NBDA_COURSE.CH06_RETAIL.ORDERS
WHERE  STATUS = 'DELIVERED'
GROUP  BY CUSTOMER_ID
ORDER  BY lifetime_value DESC
LIMIT  10;

ALTER SESSION UNSET QUERY_TAG;

/* ---------------------------------------------------------------------
   STEP 8  Measure each workload: tags, warehouses, time and queuing
   --------------------------------------------------------------------- */
USE ROLE SYSADMIN;
USE WAREHOUSE NBDA_LEARN_WH;
SELECT QUERY_TAG, WAREHOUSE_NAME, WAREHOUSE_SIZE, ROLE_NAME,
       TOTAL_ELAPSED_TIME     AS elapsed_ms,
       QUEUED_OVERLOAD_TIME   AS queued_ms,
       LEFT(QUERY_TEXT, 50)   AS query_text
FROM   TABLE(NBDA_COURSE.INFORMATION_SCHEMA.QUERY_HISTORY(RESULT_LIMIT => 100))
WHERE  QUERY_TAG LIKE 'urbancart%'
ORDER  BY START_TIME;

-- Account-wide view (ACCOUNT_USAGE lags up to 3 hours; run it later as ACCOUNTADMIN):
-- USE ROLE ACCOUNTADMIN;
-- SELECT WAREHOUSE_NAME, ROUND(SUM(CREDITS_USED), 4) AS credits
-- FROM   SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_METERING_HISTORY
-- WHERE  WAREHOUSE_NAME LIKE 'URBANCART%'
--   AND  START_TIME >= DATEADD(day, -1, CURRENT_TIMESTAMP())
-- GROUP  BY 1 ORDER BY 2 DESC;
-- SELECT WAREHOUSE_NAME, ROUND(AVG(AVG_RUNNING), 3) AS avg_running,
--        ROUND(AVG(AVG_QUEUED_LOAD), 3) AS avg_queued
-- FROM   SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_LOAD_HISTORY
-- WHERE  WAREHOUSE_NAME LIKE 'URBANCART%'
--   AND  START_TIME >= DATEADD(day, -1, CURRENT_TIMESTAMP())
-- GROUP  BY 1;

/* ---------------------------------------------------------------------
   STEP 9  Clean-up: remove the chapter's warehouses and role
   --------------------------------------------------------------------- */
DROP WAREHOUSE IF EXISTS URBANCART_ETL_WH;
DROP WAREHOUSE IF EXISTS URBANCART_BI_WH;
DROP WAREHOUSE IF EXISTS URBANCART_ADHOC_WH;
USE ROLE USERADMIN;
DROP ROLE IF EXISTS URBANCART_ANALYST;
USE ROLE SYSADMIN;
SHOW WAREHOUSES;                       -- NBDA_LEARN_WH remains
-- Keep NBDA_COURSE and NBDA_LEARN_WH. To remove this chapter's data later:
-- DROP SCHEMA IF EXISTS NBDA_COURSE.CH06_RETAIL;
