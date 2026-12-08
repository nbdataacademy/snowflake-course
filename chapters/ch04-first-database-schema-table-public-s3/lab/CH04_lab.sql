/* =====================================================================
   NB Data Academy | Snowflake Course | Chapter 04
   First Database, Schema, Table & Public S3 CSV Bulk Load
   File   : CH04_lab.sql
   Domain : Healthcare - CareBridge Clinics (fictional, synthetic data)
   Files  : patients.csv (2,000 rows) + appointments_01..05.csv (2,000 each)
   Cost   : about 0.05 credits on X-Small
   ---------------------------------------------------------------------
   BEFORE RECORDING: upload the 6 CSV files to the NB Data Academy public
   bucket (see CH04_run_sheet.md, "One-time S3 setup") and replace
   s3://nbda-public-datasets/snowflake-course/ch04/ below with your path.
   ===================================================================== */

/* STEP 1  Session variables + IDENTIFIER() --------------------------- */
SET role_name   = 'SYSADMIN';
SET wh_name     = 'NBDA_LEARN_WH';
SET schema_name = 'NBDA_COURSE.CH04_HEALTHCARE';

USE ROLE IDENTIFIER($role_name);
USE WAREHOUSE IDENTIFIER($wh_name);
CREATE SCHEMA IF NOT EXISTS IDENTIFIER($schema_name)
  COMMENT = 'Chapter 04 - CareBridge Clinics first load';
USE SCHEMA IDENTIFIER($schema_name);
SHOW VARIABLES;

/* STEP 2  Tables (right data types + audit columns) ------------------ */
CREATE OR REPLACE TABLE PATIENTS (
    MRN            VARCHAR(12)   NOT NULL COMMENT 'Medical record number (synthetic)',
    FULL_NAME      VARCHAR(100)           COMMENT 'Last, First',
    BIRTH_DATE     DATE,
    GENDER         VARCHAR(1)             COMMENT 'F, M, X or NULL',
    CITY           VARCHAR(50),
    PAYER          VARCHAR(50)            COMMENT 'Insurer, scheme or Self-Pay',
    REGISTERED_ON  DATE,
    LOADED_AT      TIMESTAMP_NTZ          COMMENT 'Audit: load time',
    SOURCE_FILE    VARCHAR(300)           COMMENT 'Audit: file the row came from'
) COMMENT = 'CareBridge patients - raw load';

CREATE OR REPLACE TABLE APPOINTMENTS (
    APPOINTMENT_ID VARCHAR(12)   NOT NULL,
    MRN            VARCHAR(12)   NOT NULL,
    APPT_DATE      DATE,
    APPT_TIME      TIME,
    CLINIC_ID      VARCHAR(6),
    DEPARTMENT     VARCHAR(40),
    DOCTOR_ID      VARCHAR(8),
    STATUS         VARCHAR(12)            COMMENT 'COMPLETED, NO_SHOW, CANCELLED',
    FEE_USD        NUMBER(10,2)           COMMENT 'Exact money - never FLOAT',
    NOTES          VARCHAR(200),
    LOADED_AT      TIMESTAMP_NTZ,
    SOURCE_FILE    VARCHAR(300)
) COMMENT = 'CareBridge appointments - raw load';

/* STEP 3  A reusable CSV file format --------------------------------- */
CREATE OR REPLACE FILE FORMAT FF_CAREBRIDGE_CSV
  TYPE = CSV
  SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  NULL_IF = ('', 'NULL', 'null')
  EMPTY_FIELD_AS_NULL = TRUE
  DATE_FORMAT = 'YYYY-MM-DD'
  TIME_FORMAT = 'HH24:MI:SS'
  COMMENT = 'CareBridge nightly CSV extracts';

/* STEP 4  External stage on the public bucket (no credentials) ------- */
CREATE OR REPLACE STAGE STG_CAREBRIDGE
  URL = 's3://nbda-public-datasets/snowflake-course/ch04/'
  FILE_FORMAT = FF_CAREBRIDGE_CSV
  COMMENT = 'Public S3 folder with CareBridge files';

LIST @STG_CAREBRIDGE;                    -- expect 6 files

/* No bucket yet? Fallback: create an internal stage and upload the files
   in Snowsight (Catalog > Database Explorer > stage > + Files):
   CREATE OR REPLACE STAGE STG_CAREBRIDGE FILE_FORMAT = FF_CAREBRIDGE_CSV;
   Upload patients.csv into folder patients/ and the five appointment
   files into folder appointments/. Every step below then works unchanged. */

/* STEP 5  Peek inside staged files before loading -------------------- */
SELECT METADATA$FILENAME AS file_name, METADATA$FILE_ROW_NUMBER AS row_num,
       $1 AS mrn, $2 AS full_name, $6 AS payer
FROM   @STG_CAREBRIDGE/patients/ (FILE_FORMAT => 'FF_CAREBRIDGE_CSV')
LIMIT  10;

/* STEP 6  COPY INTO, filling the audit columns ------------------------
   (Selecting columns inside COPY is a "COPY transformation" - Ch 17.)  */
COPY INTO PATIENTS (MRN, FULL_NAME, BIRTH_DATE, GENDER, CITY, PAYER, REGISTERED_ON, LOADED_AT, SOURCE_FILE)
FROM (
  SELECT $1, $2, $3, $4, $5, $6, $7, CURRENT_TIMESTAMP(), METADATA$FILENAME
  FROM @STG_CAREBRIDGE/patients/
)
ON_ERROR = 'ABORT_STATEMENT';            -- expect 1 file, 2,000 rows loaded

COPY INTO APPOINTMENTS (APPOINTMENT_ID, MRN, APPT_DATE, APPT_TIME, CLINIC_ID, DEPARTMENT,
                        DOCTOR_ID, STATUS, FEE_USD, NOTES, LOADED_AT, SOURCE_FILE)
FROM (
  SELECT $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, CURRENT_TIMESTAMP(), METADATA$FILENAME
  FROM @STG_CAREBRIDGE/appointments/
)
ON_ERROR = 'ABORT_STATEMENT';            -- expect 5 files, 2,000 rows each

/* STEP 7  Run it again: load metadata (64 days) skips everything ----- */
COPY INTO APPOINTMENTS (APPOINTMENT_ID, MRN, APPT_DATE, APPT_TIME, CLINIC_ID, DEPARTMENT,
                        DOCTOR_ID, STATUS, FEE_USD, NOTES, LOADED_AT, SOURCE_FILE)
FROM (
  SELECT $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, CURRENT_TIMESTAMP(), METADATA$FILENAME
  FROM @STG_CAREBRIDGE/appointments/
);                                       -- "Copy executed with 0 files processed."

/* STEP 8  Verify the load --------------------------------------------- */
-- 8a  Reconcile per file
SELECT SOURCE_FILE, COUNT(*) AS rows_loaded FROM APPOINTMENTS GROUP BY 1 ORDER BY 1;  -- 5 x 2,000
SELECT COUNT(*) AS patients FROM PATIENTS;                                           -- 2,000

-- 8b  NULL handling worked?
SELECT COUNT_IF(PAYER IS NULL)  AS null_payer,      -- 48 (the word NULL became a real NULL)
       COUNT_IF(CITY IS NULL)   AS null_city,       -- 37 (empty field)
       COUNT_IF(GENDER IS NULL) AS null_gender      -- 20
FROM PATIENTS;
SELECT FULL_NAME FROM PATIENTS LIMIT 5;             -- "Last, First" stayed in one column

-- 8c  Load history (last 14 days)
SELECT FILE_NAME, STATUS, ROW_COUNT, ROW_PARSED, FIRST_ERROR_MESSAGE, LAST_LOAD_TIME
FROM   TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
         TABLE_NAME => 'APPOINTMENTS',
         START_TIME => DATEADD(hour, -2, CURRENT_TIMESTAMP())))
ORDER  BY FILE_NAME;

/* STEP 9  The business question: no-show rate and revenue by clinic -- */
SELECT CLINIC_ID,
       COUNT(*)                                            AS appointments,
       COUNT_IF(STATUS = 'NO_SHOW')                        AS no_shows,
       ROUND(100 * COUNT_IF(STATUS = 'NO_SHOW') / COUNT(*), 1) AS no_show_pct,
       SUM(FEE_USD)                                        AS revenue_usd
FROM   APPOINTMENTS
GROUP  BY CLINIC_ID
ORDER  BY no_show_pct DESC;   -- CB07 highest at 14.1%; total revenue 720,125.00

/* STEP 10  Clean-up ------------------------------------------------------ */
ALTER WAREHOUSE NBDA_LEARN_WH SUSPEND;   -- 'Invalid state' = already suspended, fine
-- Keep CH04_HEALTHCARE: Chapter 10 reuses the patient data idea for access control.
