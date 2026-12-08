/* =====================================================================
   NB Data Academy | Snowflake Course | Chapter 05
   Snowflake Editions, Credits, Billing & ACCOUNT_USAGE Cost Auditing
   File   : CH05_lab.sql
   Domain : FinOps / SaaS - CloudLedger (fictional company)
   Data   : YOUR OWN account usage (from Chapters 1-4) + CREDIT_RATE_CARD
   Note   : ACCOUNT_USAGE views lag (metering up to 3 h, attributed credits
            up to 6 h). Run this lab a few hours after Chapters 1-4.
   Cost   : about 0.05 credits on X-Small
   ===================================================================== */

/* STEP 1  Build our own objects as SYSADMIN ------------------------- */
USE ROLE SYSADMIN;
USE WAREHOUSE NBDA_LEARN_WH;
CREATE SCHEMA IF NOT EXISTS NBDA_COURSE.CH05_FINOPS COMMENT = 'Chapter 05 - CloudLedger cost audit';
USE SCHEMA NBDA_COURSE.CH05_FINOPS;

/* STEP 1b CloudLedger's rate card ----------
   ILLUSTRATIVE teaching values only. Real prices depend on edition,
   cloud, region and contract - see snowflake.com pricing and your bill. */
CREATE OR REPLACE TABLE CREDIT_RATE_CARD (
    EDITION            VARCHAR(20),
    CLOUD              VARCHAR(10),
    USD_PER_CREDIT     NUMBER(6,2),
    USD_PER_TB_MONTH   NUMBER(6,2),
    NOTE               VARCHAR(80)
) COMMENT = 'Illustrative prices for teaching - not real quotes';

INSERT INTO CREDIT_RATE_CARD VALUES
  ('STANDARD',          'AWS',   2.00, 23.00, 'Illustrative - matches the docs worked example'),
  ('ENTERPRISE',        'AWS',   3.00, 23.00, 'Illustrative teaching value'),
  ('BUSINESS_CRITICAL', 'AWS',   4.00, 23.00, 'Illustrative teaching value'),
  ('STANDARD',          'AZURE', 2.00, 23.00, 'Illustrative teaching value'),
  ('ENTERPRISE',        'AZURE', 3.00, 23.00, 'Illustrative teaching value'),
  ('BUSINESS_CRITICAL', 'AZURE', 4.00, 23.00, 'Illustrative teaching value'),
  ('STANDARD',          'GCP',   2.00, 23.00, 'Illustrative teaching value'),
  ('ENTERPRISE',        'GCP',   3.00, 23.00, 'Illustrative teaching value'),
  ('BUSINESS_CRITICAL', 'GCP',   4.00, 23.00, 'Illustrative teaching value'),
  ('STANDARD',          'ANY',   2.00, 40.00, 'Illustrative on-demand storage example'),
  ('ENTERPRISE',        'ANY',   3.00, 40.00, 'Illustrative on-demand storage example'),
  ('BUSINESS_CRITICAL', 'ANY',   4.00, 40.00, 'Illustrative on-demand storage example');


/* STEP 1c ACCOUNT_USAGE needs ACCOUNTADMIN (or a role granted access) */
USE ROLE ACCOUNTADMIN;     -- ACCOUNTADMIN inherits SYSADMIN, so it can read the rate card
SELECT CURRENT_ACCOUNT_NAME() AS account, CURRENT_REGION() AS region;

/* STEP 2  Credits by warehouse, last 30 days ------------------------- */
SELECT WAREHOUSE_NAME,
       ROUND(SUM(CREDITS_USED_COMPUTE), 4)        AS compute_credits,
       ROUND(SUM(CREDITS_USED_CLOUD_SERVICES), 4) AS cloud_services_credits,
       ROUND(SUM(CREDITS_USED), 4)                AS total_credits
FROM   SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_METERING_HISTORY
WHERE  START_TIME >= DATEADD(day, -30, CURRENT_TIMESTAMP())
GROUP  BY WAREHOUSE_NAME
ORDER  BY total_credits DESC;

/* STEP 3  Credits by hour: when did the spend happen? ---------------- */
SELECT DATE_TRUNC('hour', START_TIME) AS hour, WAREHOUSE_NAME, ROUND(SUM(CREDITS_USED), 4) AS credits
FROM   SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_METERING_HISTORY
WHERE  START_TIME >= DATEADD(day, -7, CURRENT_TIMESTAMP())
GROUP  BY 1, 2
ORDER  BY 1 DESC, 3 DESC;

/* STEP 4  Billed credits per day (includes the cloud services adjustment) */
SELECT USAGE_DATE, SERVICE_TYPE,
       ROUND(SUM(CREDITS_USED_COMPUTE), 4)              AS compute,
       ROUND(SUM(CREDITS_USED_CLOUD_SERVICES), 4)       AS cloud_services,
       ROUND(SUM(CREDITS_ADJUSTMENT_CLOUD_SERVICES), 4) AS cloud_services_adjustment,
       ROUND(SUM(CREDITS_BILLED), 4)                    AS billed
FROM   SNOWFLAKE.ACCOUNT_USAGE.METERING_DAILY_HISTORY
WHERE  USAGE_DATE >= DATEADD(day, -30, CURRENT_DATE())
GROUP  BY 1, 2
ORDER  BY 1 DESC, 2;

/* STEP 5  Idle cost: compute credits not attributed to any query ------ */
SELECT WAREHOUSE_NAME,
       ROUND(SUM(CREDITS_USED_COMPUTE), 4)                                          AS compute_credits,
       ROUND(SUM(CREDITS_ATTRIBUTED_COMPUTE_QUERIES), 4)                            AS query_credits,
       ROUND(SUM(CREDITS_USED_COMPUTE) - SUM(CREDITS_ATTRIBUTED_COMPUTE_QUERIES), 4) AS idle_credits,
       ROUND(100 * (SUM(CREDITS_USED_COMPUTE) - SUM(CREDITS_ATTRIBUTED_COMPUTE_QUERIES))
             / NULLIF(SUM(CREDITS_USED_COMPUTE), 0), 1)                             AS idle_pct
FROM   SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_METERING_HISTORY
WHERE  START_TIME >= DATEADD(day, -30, CURRENT_DATE())
GROUP  BY WAREHOUSE_NAME
ORDER  BY idle_credits DESC;

/* STEP 6  Storage: account and per database --------------------------- */
SELECT USAGE_DATE,
       ROUND(STORAGE_BYTES  / POWER(1024, 3), 3) AS table_gb,
       ROUND(STAGE_BYTES    / POWER(1024, 3), 3) AS stage_gb,
       ROUND(FAILSAFE_BYTES / POWER(1024, 3), 3) AS failsafe_gb
FROM   SNOWFLAKE.ACCOUNT_USAGE.STORAGE_USAGE
ORDER  BY USAGE_DATE DESC
LIMIT  14;

SELECT USAGE_DATE, DATABASE_NAME,
       ROUND(AVERAGE_DATABASE_BYTES / POWER(1024, 3), 3) AS database_gb,
       ROUND(AVERAGE_FAILSAFE_BYTES / POWER(1024, 3), 3) AS failsafe_gb
FROM   SNOWFLAKE.ACCOUNT_USAGE.DATABASE_STORAGE_USAGE_HISTORY
WHERE  USAGE_DATE >= DATEADD(day, -7, CURRENT_DATE())
ORDER  BY USAGE_DATE DESC, database_gb DESC;

/* STEP 7  Credits into dollars with the rate card (created in STEP 1b) */
-- Your account's last 30 days in illustrative dollars (Business Critical, AWS)
WITH c AS (
  SELECT WAREHOUSE_NAME, SUM(CREDITS_USED) AS credits
  FROM   SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_METERING_HISTORY
  WHERE  START_TIME >= DATEADD(day, -30, CURRENT_TIMESTAMP())
  GROUP  BY WAREHOUSE_NAME
)
SELECT c.WAREHOUSE_NAME, ROUND(c.credits, 4) AS credits,
       r.USD_PER_CREDIT, ROUND(c.credits * r.USD_PER_CREDIT, 2) AS est_usd
FROM   c
JOIN   CREDIT_RATE_CARD r ON r.EDITION = 'BUSINESS_CRITICAL' AND r.CLOUD = 'AWS'
ORDER  BY est_usd DESC;

/* STEP 8  What drove the cost? Ten longest queries, last 7 days ------- */
SELECT QUERY_ID, USER_NAME, WAREHOUSE_NAME, WAREHOUSE_SIZE,
       ROUND(TOTAL_ELAPSED_TIME / 1000, 1) AS seconds,
       LEFT(QUERY_TEXT, 80)               AS query_text
FROM   SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE  START_TIME >= DATEADD(day, -7, CURRENT_TIMESTAMP())
  AND  WAREHOUSE_NAME IS NOT NULL
ORDER  BY TOTAL_ELAPSED_TIME DESC
LIMIT  10;

/* STEP 9  Warehouse settings audit: who could burn credits? ---------- */
SHOW WAREHOUSES;
SELECT "name" AS warehouse, "size", "auto_suspend", "auto_resume", "min_cluster_count", "max_cluster_count"
FROM   TABLE(RESULT_SCAN(LAST_QUERY_ID()))
ORDER  BY "auto_suspend" DESC NULLS FIRST;   -- NULL or large auto_suspend = risk

/* STEP 10  Clean-up ------------------------------------------------------- */
USE ROLE SYSADMIN;
ALTER WAREHOUSE NBDA_LEARN_WH SUSPEND;   -- 'Invalid state' = already suspended, fine
