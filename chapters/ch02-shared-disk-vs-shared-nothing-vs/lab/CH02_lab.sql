/* =====================================================================
   NB Data Academy | Snowflake Course | Chapter 02
   Shared-Disk vs Shared-Nothing vs Snowflake 3-Layer Architecture
   File   : CH02_lab.sql   (Projects > Workspaces > NBDA_Snowflake_Course)
   Domain : Banking - Meridian Bank (fictional company, synthetic data)
   Data   : CORE_TXN, 10,000,000 rows generated in SQL (no files needed)
   Cost   : about 0.1 credits on X-Small
   ===================================================================== */

/* STEP 1  Context ---------------------------------------------------- */
USE ROLE SYSADMIN;
USE WAREHOUSE NBDA_LEARN_WH;
CREATE SCHEMA IF NOT EXISTS NBDA_COURSE.CH02_BANKING
  COMMENT = 'Chapter 02 - Meridian Bank core ledger';
USE SCHEMA NBDA_COURSE.CH02_BANKING;

-- Turn off the result cache for this session so every timing is real compute
ALTER SESSION SET USE_CACHED_RESULT = FALSE;

/* STEP 2  Generate 10 million core-banking transactions ---------------
   Deterministic: values come from HASH(row number), so every learner
   gets exactly the same data. Two years, 2025-01-01 to 2026-12-31,
   ordered by time like a real ledger (about 1 transaction every 6.3 s). */
CREATE OR REPLACE TABLE CORE_TXN
  COMMENT = 'Meridian Bank - synthetic core ledger, 2025-2026'
AS
WITH g AS (
  SELECT SEQ8() AS n
  FROM TABLE(GENERATOR(ROWCOUNT => 10000000))
)
SELECT
  'TXN' || LPAD(n + 1, 9, '0')                                           AS TXN_ID,
  DATEADD(second, FLOOR(n * 6.3072)::INT, '2025-01-01 00:00:00'::TIMESTAMP_NTZ) AS TXN_TS,
  'ACC' || LPAD(MOD(ABS(HASH(n, 1)), 400000) + 1, 7, '0')               AS ACCOUNT_ID,
  'BR'  || LPAD(MOD(ABS(HASH(n, 2)), 120) + 1, 3, '0')                  AS BRANCH_ID,
  DECODE(MOD(ABS(HASH(n, 3)), 5), 0,'CARD', 1,'ONLINE', 2,'ATM', 3,'MOBILE', 4,'BRANCH') AS CHANNEL,
  IFF(MOD(ABS(HASH(n, 4)), 100) < 62, 'DEBIT', 'CREDIT')                AS TXN_TYPE,
  ROUND(5 + MOD(ABS(HASH(n, 5)), 250000) / 100.0, 2)                    AS AMOUNT,
  'USD'                                                                   AS CURRENCY,
  DECODE(MOD(ABS(HASH(n, 6)), 8), 0,'GROCERY', 1,'FUEL', 2,'TRAVEL', 3,'UTILITIES',
         4,'SALARY', 5,'TRANSFER', 6,'DINING', 7,'ELECTRONICS')         AS CATEGORY,
  (MOD(ABS(HASH(n, 7)), 1000) = 0)                                        AS AML_FLAG
FROM g
ORDER BY TXN_TS;

/* STEP 3  Storage layer: rows and compressed bytes ------------------- */
SHOW TABLES LIKE 'CORE_TXN';           -- read the "rows" and "bytes" columns
SELECT COUNT(*) AS txn_rows FROM CORE_TXN;   -- 10,000,000 (answered from metadata)

/* STEP 4  Compute layer: a second, independent warehouse ------------- */
CREATE WAREHOUSE IF NOT EXISTS NBDA_FRAUD_WH
  WAREHOUSE_SIZE = 'XSMALL' AUTO_SUSPEND = 60 AUTO_RESUME = TRUE INITIALLY_SUSPENDED = TRUE
  COMMENT = 'Chapter 02 demo - fraud team warehouse';

-- Finance close on the learn warehouse
USE WAREHOUSE NBDA_LEARN_WH;
SELECT BRANCH_ID, TXN_TYPE, COUNT(*) AS txns, SUM(AMOUNT) AS total_amount
FROM   CORE_TXN
WHERE  TXN_TS >= '2026-03-01' AND TXN_TS < '2026-04-01'
GROUP  BY BRANCH_ID, TXN_TYPE
ORDER  BY BRANCH_ID, TXN_TYPE;

-- Fraud scan on the fraud warehouse: same table, different compute
USE WAREHOUSE NBDA_FRAUD_WH;
SELECT ACCOUNT_ID, COUNT(*) AS flagged_txns, SUM(AMOUNT) AS flagged_amount
FROM   CORE_TXN
WHERE  AML_FLAG
GROUP  BY ACCOUNT_ID
ORDER  BY flagged_amount DESC
LIMIT  20;

SHOW WAREHOUSES LIKE 'NBDA_%';          -- both warehouses, one copy of data

/* STEP 5  Elastic compute: resize in seconds, no data moves ---------- */
ALTER WAREHOUSE NBDA_FRAUD_WH SET WAREHOUSE_SIZE = 'SMALL';
SELECT CHANNEL, CATEGORY, COUNT(*) AS txns, ROUND(AVG(AMOUNT), 2) AS avg_amount
FROM   CORE_TXN
GROUP  BY CHANNEL, CATEGORY
ORDER  BY txns DESC;
ALTER WAREHOUSE NBDA_FRAUD_WH SET WAREHOUSE_SIZE = 'XSMALL';

/* STEP 6  Cloud services: pruning with metadata ------------------------
   Open Query Profile for each query and compare
   "Partitions scanned" with "Partitions total".                        */
USE WAREHOUSE NBDA_LEARN_WH;
-- 6a  one day: most micro-partitions are pruned
SELECT COUNT(*) AS txns, SUM(AMOUNT) AS total_amount
FROM   CORE_TXN
WHERE  TXN_TS >= '2026-03-15' AND TXN_TS < '2026-03-16';

-- 6b  no filter on time: every micro-partition is scanned
SELECT COUNT(*) AS txns, SUM(AMOUNT) AS total_amount
FROM   CORE_TXN
WHERE  CATEGORY = 'TRAVEL';

/* STEP 7  Query history for this lab ---------------------------------- */
SELECT QUERY_ID, WAREHOUSE_NAME, LEFT(QUERY_TEXT, 60) AS query_text,
       TOTAL_ELAPSED_TIME AS elapsed_ms, START_TIME
FROM   TABLE(NBDA_COURSE.INFORMATION_SCHEMA.QUERY_HISTORY(RESULT_LIMIT => 30))
WHERE  QUERY_TEXT ILIKE '%CORE_TXN%'
ORDER  BY START_TIME DESC;

/* STEP 8  Clean-up ----------------------------------------------------- */
ALTER SESSION UNSET USE_CACHED_RESULT;
DROP WAREHOUSE IF EXISTS NBDA_FRAUD_WH;
ALTER WAREHOUSE NBDA_LEARN_WH SUSPEND;   -- 'Invalid state' = already suspended, fine
-- Keep CH02_BANKING.CORE_TXN: Chapters 07-09 reuse it.
