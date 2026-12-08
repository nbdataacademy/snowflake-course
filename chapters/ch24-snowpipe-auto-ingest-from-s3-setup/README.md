# Chapter 24 · Snowpipe Auto-Ingest from S3: Setup & Troubleshooting

*NB Data Academy · Snowflake Complete Course · Module 4: Cloud & Semi-Structured Loading*

> Drop a file in S3, see it in Snowflake about a minute later, with no warehouse running. That's Snowpipe.

## After this chapter you can
- Create a pipe with AUTO_INGEST from an S3 stage
- Connect the S3 event notification to the pipe's SQS queue
- Check health with SYSTEM$PIPE_STATUS and COPY_HISTORY
- Backfill with ALTER PIPE … REFRESH
- Pause, resume and estimate cost per GB

## Key concepts
### Setup
- Storage integration → external stage → CREATE PIPE … AUTO_INGEST = TRUE AS COPY INTO …
- SHOW PIPES → notification_channel (SQS ARN)
- Add an S3 event notification that sends to that ARN

### Operate
- SYSTEM$PIPE_STATUS('pipe') for state and pending files
- COPY_HISTORY for loaded files and errors
- ALTER PIPE … REFRESH queues files staged in the last 7 days
- PIPE_EXECUTION_PAUSED = TRUE to pause

### Cost & behaviour
- Serverless, billed per GB ingested
- Default ON_ERROR = SKIP_FILE
- Pipe load metadata is kept 14 days
- Changing the COPY needs CREATE OR REPLACE PIPE (then refresh)

## Command reference
```sql
CREATE OR REPLACE PIPE orders_pipe AUTO_INGEST = TRUE AS
  COPY INTO raw_orders FROM @s3_raw/orders/
  FILE_FORMAT = (FORMAT_NAME = 'csv_ff');
SHOW PIPES;  -- copy notification_channel into the S3 event
SELECT SYSTEM$PIPE_STATUS('orders_pipe');
ALTER PIPE orders_pipe REFRESH;
SELECT * FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
  TABLE_NAME => 'RAW_ORDERS', START_TIME => DATEADD(hour, -24, CURRENT_TIMESTAMP())));
ALTER PIPE orders_pipe SET PIPE_EXECUTION_PAUSED = TRUE;
```

## Interview questions
**Q1. How does auto-ingest know a file arrived?**  
A cloud event notification (S3 → SQS) tells the pipe.

**Q2. How do you load files that were staged before the pipe existed?**  
ALTER PIPE … REFRESH, which queues files staged in the last 7 days.

**Q3. How is Snowpipe billed?**  
A fixed number of credits per GB ingested; text files count at uncompressed size.

**Q4. Where do you see Snowpipe errors?**  
COPY_HISTORY and SYSTEM$PIPE_STATUS (and VALIDATE_PIPE_LOAD).

**Q5. Does Snowpipe need a running warehouse?**  
No; it uses serverless compute.

## Quick quiz
1. ALTER PIPE … REFRESH loads files staged in the last…
   - A) 24 hours
   - B) 7 days
   - C) 14 days
   - D) 64 days

2. Which function shows a pipe's state and pending files?
   - A) SYSTEM$PIPE_STATUS
   - B) PIPE_INFO
   - C) SHOW TASKS
   - D) GET_PIPE

3. Snowpipe file loads are now billed per…
   - A) Second of compute
   - B) GB ingested
   - C) File
   - D) Query

<details><summary>Answers</summary>

1. **B**: REFRESH queues files staged within the past 7 days.  
2. **A**: SYSTEM$PIPE_STATUS returns JSON with executionState and pendingFileCount.  
3. **B**: Snowflake moved Snowpipe to a fixed credit-per-GB model.  

</details>

## Official Snowflake docs
- [Introduction to Snowpipe](https://docs.snowflake.com/en/user-guide/data-load-snowpipe-intro)
- [Snowpipe costs](https://docs.snowflake.com/en/user-guide/data-load-snowpipe-billing)
- [Automating Snowpipe for S3](https://docs.snowflake.com/en/user-guide/data-load-snowpipe-auto-s3)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.