# Chapter 20 · Unloading Data: COPY INTO Location, Partitions & GET

*NB Data Academy · Snowflake Complete Course · Module 3: Data Movement: Loading & Unloading*

> Getting data OUT of Snowflake is one COPY away: CSV, JSON or Parquet, one file or thousands.

## After this chapter you can
- Unload a table or a query to a stage
- Control file size, compression, headers and SINGLE files
- Partition unloaded files with PARTITION BY
- Download files with GET
- Unload to user, table and named stages

## Key concepts
### COPY INTO @location
- FROM a table or (a query)
- FILE_FORMAT: CSV, JSON, Parquet
- HEADER = TRUE adds column names (CSV)

### File control
- MAX_FILE_SIZE (default 16 MB)
- SINGLE = TRUE writes one file
- OVERWRITE = TRUE replaces existing files
- PARTITION BY expression → folder per value

### Download
- GET @stage/path file:///local/ (SnowSQL / Snowflake CLI)
- Or unload straight to S3/Azure/GCS via an external stage

## Command reference
```sql
COPY INTO @unload_stage/sales/
  FROM (SELECT * FROM sales WHERE sale_date >= '2026-01-01')
  FILE_FORMAT = (TYPE = CSV COMPRESSION = GZIP) HEADER = TRUE;
COPY INTO @unload_stage/one/sales.csv FROM sales
  FILE_FORMAT = (TYPE = CSV COMPRESSION = NONE) SINGLE = TRUE HEADER = TRUE
  MAX_FILE_SIZE = 104857600;
COPY INTO @unload_stage/pq/ FROM sales
  PARTITION BY ('region=' || region) FILE_FORMAT = (TYPE = PARQUET);
GET @unload_stage/one/ file:///tmp/exports/;  -- SnowSQL / Snowflake CLI
```

## Interview questions
**Q1. How do you unload exactly one file?**  
SINGLE = TRUE, raising MAX_FILE_SIZE if the data is bigger than 16 MB.

**Q2. Can you unload the result of a query?**  
Yes: COPY INTO @stage FROM (SELECT …).

**Q3. What does PARTITION BY do on unload?**  
Writes files into folders based on an expression, e.g. region=APAC/.

**Q4. Which formats can you unload to?**  
CSV and other delimited text, JSON and Parquet.

**Q5. How do you download unloaded files?**  
GET from SnowSQL/Snowflake CLI, or read them from the cloud bucket of an external stage.

## Quick quiz
1. Default MAX_FILE_SIZE when unloading?
   - A) 1 MB
   - B) 16 MB
   - C) 100 MB
   - D) 5 GB

2. Which option writes one output file?
   - A) ONE_FILE
   - B) SINGLE = TRUE
   - C) MERGE = TRUE
   - D) COMBINE

3. Which command downloads staged files to your computer?
   - A) PUT
   - B) GET
   - C) COPY
   - D) LIST

<details><summary>Answers</summary>

1. **B**: Unloaded files default to about 16 MB each.  
2. **B**: SINGLE = TRUE produces a single file.  
3. **B**: GET downloads; PUT uploads.  

</details>

## Official Snowflake docs
- [COPY INTO <location>](https://docs.snowflake.com/en/sql-reference/sql/copy-into-location)
- [Overview of data unloading](https://docs.snowflake.com/en/user-guide/data-unload-overview)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.