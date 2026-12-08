# Chapter 23 · Load Parquet with INFER_SCHEMA & MATCH_BY_COLUMN_NAME

*NB Data Academy · Snowflake Complete Course · Module 4: Cloud & Semi-Structured Loading*

> Stop typing 80 column definitions by hand. INFER_SCHEMA reads the Parquet file and builds the table for you.

## After this chapter you can
- Query Parquet files directly on a stage
- Detect columns and types with INFER_SCHEMA
- Create a table from the files with USING TEMPLATE
- Load by name with MATCH_BY_COLUMN_NAME
- Transform Parquet fields during COPY

## Key concepts
### Parquet basics
- Columnar, typed, compressed: ideal for analytics
- Each row arrives as one object in $1

### INFER_SCHEMA
- TABLE(INFER_SCHEMA(LOCATION => '@stage', FILE_FORMAT => 'fmt'))
- Works for Parquet, Avro, ORC, JSON and CSV
- Returns COLUMN_NAME, TYPE, NULLABLE, EXPRESSION

### Create & load
- CREATE TABLE … USING TEMPLATE (SELECT ARRAY_AGG(OBJECT_CONSTRUCT(*)) …)
- COPY … MATCH_BY_COLUMN_NAME = CASE_INSENSITIVE
- Or COPY transformation: SELECT $1:col::TYPE …

## Command reference
```sql
CREATE OR REPLACE FILE FORMAT pq_ff TYPE = PARQUET;
SELECT * FROM TABLE(INFER_SCHEMA(LOCATION => '@pq_stage', FILE_FORMAT => 'pq_ff'));
CREATE OR REPLACE TABLE trips USING TEMPLATE (
  SELECT ARRAY_AGG(OBJECT_CONSTRUCT(*)) WITHIN GROUP (ORDER BY order_id)
  FROM TABLE(INFER_SCHEMA(LOCATION => '@pq_stage', FILE_FORMAT => 'pq_ff')));
COPY INTO trips FROM @pq_stage FILE_FORMAT = (FORMAT_NAME = 'pq_ff')
  MATCH_BY_COLUMN_NAME = CASE_INSENSITIVE;
SELECT $1:trip_id::NUMBER AS trip_id FROM @pq_stage (FILE_FORMAT => 'pq_ff') LIMIT 5;
```

## Interview questions
**Q1. What does INFER_SCHEMA return?**  
Column names, data types, nullability and an expression for each column found in the files.

**Q2. How do you create a table straight from Parquet files?**  
CREATE TABLE … USING TEMPLATE with the INFER_SCHEMA output.

**Q3. What does MATCH_BY_COLUMN_NAME do?**  
Loads file columns into table columns with the same name, in any order.

**Q4. Why ORDER BY order_id in the template?**  
To keep the column order of the files when creating the table.

**Q5. How does a Parquet row look before loading?**  
As one object in $1, read with $1:column_name.

## Quick quiz
1. Which function detects column names and types from staged files?
   - A) DESCRIBE FILE
   - B) INFER_SCHEMA
   - C) GET_DDL
   - D) PARSE_SCHEMA

2. CREATE TABLE … ___ (SELECT ARRAY_AGG(OBJECT_CONSTRUCT(*)) …)
   - A) LIKE
   - B) USING TEMPLATE
   - C) CLONE
   - D) AS COPY

3. Which COPY option maps Parquet columns by name?
   - A) MATCH_BY_COLUMN_NAME
   - B) PARSE_HEADER
   - C) AUTO_MAP
   - D) BY_NAME

<details><summary>Answers</summary>

1. **B**: INFER_SCHEMA reads the file metadata.  
2. **B**: USING TEMPLATE builds columns from INFER_SCHEMA output.  
3. **A**: MATCH_BY_COLUMN_NAME = CASE_INSENSITIVE or CASE_SENSITIVE.  

</details>

## Official Snowflake docs
- [INFER_SCHEMA](https://docs.snowflake.com/en/sql-reference/functions/infer_schema)
- [Loading Parquet data](https://docs.snowflake.com/en/user-guide/script-data-load-transform-parquet)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.