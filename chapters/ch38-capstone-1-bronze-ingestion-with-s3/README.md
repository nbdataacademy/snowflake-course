# Chapter 38 · Capstone 1: Bronze Ingestion with S3, Snowpipe & JSON

*NB Data Academy · Snowflake Complete Course · Module 8: Capstone: Medallion Pipeline + AI*

> Capstone time. We build a real medallion pipeline, starting with a Bronze layer that never loses a file.

## After this chapter you can
- Design the Bronze-Silver-Gold medallion architecture
- Set up a storage integration, stage and file formats
- Auto-ingest CSV and JSON with Snowpipe
- Keep raw data with audit columns and file lineage
- Monitor ingestion and handle bad files

## Key concepts
### Bronze rules
- Land data as-is (VARIANT for JSON)
- Add _src_file, _loaded_at, _row_number
- Never update Bronze; append only

### Objects
- Storage integration → external stage → file formats
- One pipe per source feed
- Error table for rejected records

### Checks
- SYSTEM$PIPE_STATUS
- COPY_HISTORY: files, rows, errors
- Row counts vs source manifest

## Command reference
```sql
CREATE OR REPLACE TABLE bronze.orders_raw (
  v VARIANT, _src_file STRING, _loaded_at TIMESTAMP_LTZ);
CREATE OR REPLACE PIPE bronze.orders_pipe AUTO_INGEST = TRUE AS
  COPY INTO bronze.orders_raw (v, _src_file, _loaded_at)
  FROM (SELECT $1, METADATA$FILENAME, CURRENT_TIMESTAMP() FROM @bronze.s3_orders)
  FILE_FORMAT = (TYPE = JSON STRIP_OUTER_ARRAY = TRUE);
CREATE OR REPLACE STREAM bronze.orders_raw_stream ON TABLE bronze.orders_raw APPEND_ONLY = TRUE;
```

## Interview questions
**Q1. What belongs in the Bronze layer?**  
Raw data exactly as received, plus load metadata, append-only.

**Q2. Why store JSON as VARIANT in Bronze?**  
Source changes don't break the load; parsing happens in Silver.

**Q3. Why add _src_file and _loaded_at?**  
For lineage, debugging and reprocessing specific files.

**Q4. How do you know every file landed?**  
Compare COPY_HISTORY with the source file list or manifest.

**Q5. Why an append-only stream on Bronze?**  
Bronze only receives inserts, and append-only streams are cheaper.

## Quick quiz
1. In a medallion design, raw data lands in…
   - A) Gold
   - B) Silver
   - C) Bronze
   - D) Platinum

2. Best data type for raw JSON in Bronze?
   - A) STRING
   - B) VARIANT
   - C) OBJECT only
   - D) BINARY

3. Which stream type suits an insert-only Bronze table?
   - A) Standard
   - B) Append-only
   - C) Insert-only
   - D) None

<details><summary>Answers</summary>

1. **C**: Bronze keeps raw, unmodified data.  
2. **B**: VARIANT stores any JSON and allows later parsing.  
3. **B**: APPEND_ONLY = TRUE on regular tables.  

</details>

## Official Snowflake docs
- [Automating Snowpipe for S3](https://docs.snowflake.com/en/user-guide/data-load-snowpipe-auto-s3)
- [Introduction to streams](https://docs.snowflake.com/en/user-guide/streams-intro)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.