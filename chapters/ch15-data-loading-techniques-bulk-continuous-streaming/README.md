# Chapter 15 · Data Loading Techniques: Bulk, Continuous & Streaming

*NB Data Academy · Snowflake Complete Course · Module 3: Data Movement: Loading & Unloading*

> COPY INTO, Snowpipe or Snowpipe Streaming? The right choice depends on one question: how fresh must the data be?

## After this chapter you can
- Compare bulk, continuous and streaming loads
- Know when to use INSERT, CTAS and COPY INTO
- Size files for fast parallel loading
- Understand load metadata and idempotent reloads
- Pick a technique for batch, micro-batch and real time

## Key concepts
### Bulk (COPY INTO)
- Runs on your warehouse
- Best for scheduled batches
- Skips files already loaded (64-day metadata)

### Continuous (Snowpipe)
- Serverless, triggered by cloud events or REST calls
- Minutes of latency
- Billed per GB ingested

### Streaming (Snowpipe Streaming)
- Rows sent by an SDK or Kafka connector, no files
- Seconds of latency

### File sizing
- Aim for about 100–250 MB compressed per file
- Many tiny files waste overhead; one huge file can't parallelise

## Command reference
```sql
INSERT INTO dim_region VALUES (1, 'APAC');
CREATE TABLE orders_2026 AS
  SELECT * FROM raw_orders WHERE YEAR(order_date) = 2026;
COPY INTO raw_orders FROM @orders_stage FILE_FORMAT = (FORMAT_NAME = 'csv_ff');
CREATE PIPE orders_pipe AUTO_INGEST = TRUE AS
  COPY INTO raw_orders FROM @orders_stage FILE_FORMAT = (FORMAT_NAME = 'csv_ff');
```

## Interview questions
**Q1. Bulk vs continuous loading?**  
Bulk uses COPY INTO on your warehouse in batches; continuous uses Snowpipe's serverless compute as files arrive.

**Q2. What file size does Snowflake recommend?**  
Roughly 100–250 MB compressed.

**Q3. How do you avoid loading the same file twice?**  
COPY's load metadata skips files already loaded in the last 64 days.

**Q4. When would you use Snowpipe Streaming?**  
For row-level, low-latency ingestion from apps or Kafka without staging files.

**Q5. Is Snowpipe billed by warehouse time?**  
No; it's serverless and billed per GB of data ingested.

## Quick quiz
1. Which method needs no files at all?
   - A) COPY INTO
   - B) Snowpipe
   - C) Snowpipe Streaming
   - D) PUT

2. Recommended compressed size per load file?
   - A) 1–5 MB
   - B) 100–250 MB
   - C) 1–2 GB
   - D) 5 GB+

3. Snowpipe runs on…
   - A) Your warehouse
   - B) Serverless compute
   - C) The result cache
   - D) A reader account

<details><summary>Answers</summary>

1. **C**: Snowpipe Streaming ingests rows directly through an SDK or connector.  
2. **B**: About 100–250 MB compressed balances parallelism and overhead.  
3. **B**: Snowpipe uses Snowflake-managed serverless compute.  

</details>

## Official Snowflake docs
- [Overview of data loading](https://docs.snowflake.com/en/user-guide/data-load-overview)
- [Data loading considerations](https://docs.snowflake.com/en/user-guide/data-load-considerations)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.