# Chapter 04 · First Database, Schema & Table + Public S3 CSV Bulk Load

*NB Data Academy · Snowflake Complete Course · Module 1: Snowflake Architecture & Performance Management*

> Your first COPY INTO is 4 objects and 1 command. Get the file format right and the rest is easy.

## After this chapter you can
- Explain account → database → schema → objects
- Parameterise scripts with SET and IDENTIFIER()
- Create tables with the right data types
- Create a CSV file format and an external stage
- Load with COPY INTO and verify every file

## Key concepts
### Object hierarchy
- Account → Database → Schema → Tables, views, stages, file formats, pipes…
- Fully qualified name: DB.SCHEMA.OBJECT

### File format (CSV)
- SKIP_HEADER = 1 skips the header row
- FIELD_OPTIONALLY_ENCLOSED_BY = '"' handles quoted commas
- NULL_IF = ('', 'NULL') turns blanks into NULL

### Stage + COPY
- External stage = a named pointer to an S3/Azure/GCS path
- LIST @stage shows the files
- COPY INTO keeps load metadata for 64 days and skips files already loaded
- METADATA$FILENAME records which file each row came from

### Verify
- COPY output: rows_parsed vs rows_loaded per file
- COPY_HISTORY shows every file load

## Command reference
```sql
SET db = 'NBDA_COURSE';
CREATE DATABASE IF NOT EXISTS IDENTIFIER($db);
CREATE OR REPLACE FILE FORMAT csv_ff TYPE = CSV SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"' NULL_IF = ('', 'NULL');
CREATE OR REPLACE STAGE clinic_stage
  URL = 's3://<bucket>/<folder>/' FILE_FORMAT = csv_ff;
LIST @clinic_stage;
COPY INTO patients FROM @clinic_stage PATTERN = '.*patients.*[.]csv';
SELECT * FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
  TABLE_NAME => 'PATIENTS', START_TIME => DATEADD(hour, -1, CURRENT_TIMESTAMP())));
```

## Interview questions
**Q1. What is a stage?**  
A named location for data files: internal (inside Snowflake) or external (S3, Azure, GCS).

**Q2. Why does a second COPY INTO load 0 rows?**  
Load metadata remembers files loaded in the last 64 days and skips them unless FORCE = TRUE.

**Q3. What does IDENTIFIER() do?**  
Lets a string or session variable be used as an object name, so scripts can be parameterised.

**Q4. Why use a named file format?**  
Define parsing rules once and reuse them in stages and COPY commands.

**Q5. How do you record the source file of each row?**  
Select METADATA$FILENAME in a COPY transformation into a column.

## Quick quiz
1. For how long does COPY INTO remember which files it has loaded?
   - A) 24 hours
   - B) 7 days
   - C) 14 days
   - D) 64 days

2. Which option skips the first line of a CSV file?
   - A) HEADER = TRUE
   - B) SKIP_HEADER = 1
   - C) SKIP_LINES = 1
   - D) FIRST_ROW = 2

3. Which command shows the files in a stage?
   - A) SHOW FILES
   - B) LIST @stage
   - C) DESC STAGE
   - D) SELECT * FROM STAGE

<details><summary>Answers</summary>

1. **D**: Load metadata expires after 64 days.  
2. **B**: SKIP_HEADER = 1 is a CSV file format option.  
3. **B**: LIST (or LS) lists staged files with size and MD5.  

</details>

## Official Snowflake docs
- [CREATE STAGE](https://docs.snowflake.com/en/sql-reference/sql/create-stage)
- [COPY INTO <table>](https://docs.snowflake.com/en/sql-reference/sql/copy-into-table)
- [CREATE FILE FORMAT](https://docs.snowflake.com/en/sql-reference/sql/create-file-format)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.