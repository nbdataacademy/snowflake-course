# Chapter 31 · Streams & Change Data Capture: Append-Only & Staleness

*NB Data Academy · Snowflake Complete Course · Module 6: Data Sharing, Protection & Automation*

> Process only what changed since last time, without timestamps, without full reloads. That's a stream.

## After this chapter you can
- Create standard and append-only streams
- Read METADATA$ACTION, METADATA$ISUPDATE and METADATA$ROW_ID
- Consume a stream so its offset moves forward
- Give every consumer its own stream
- Avoid stale streams and use the CHANGES clause

## Key concepts
### Stream types
- Standard: inserts, updates, deletes (net changes)
- Append-only: inserts only, cheaper to read
- Insert-only: for external and Iceberg tables

### Metadata columns
- METADATA$ACTION: INSERT or DELETE
- METADATA$ISUPDATE: TRUE for update pairs
- METADATA$ROW_ID: stable row ID

### Offset rules
- Selecting doesn't move it; DML that reads the stream in a committed transaction does
- One stream per consumer

### Staleness
- Stale if unread beyond retention (extended up to MAX_DATA_EXTENSION_TIME_IN_DAYS, default 14)
- SHOW STREAMS: STALE, STALE_AFTER
- CHANGES clause needs CHANGE_TRACKING = TRUE

## Command reference
```sql
CREATE OR REPLACE STREAM orders_stream ON TABLE raw_orders;
CREATE OR REPLACE STREAM orders_new ON TABLE raw_orders APPEND_ONLY = TRUE;
SELECT order_id, METADATA$ACTION, METADATA$ISUPDATE FROM orders_stream;
INSERT INTO orders_hist (order_id, amount, action)
  SELECT order_id, amount, METADATA$ACTION FROM orders_stream;  -- moves the offset
SHOW STREAMS LIKE 'ORDERS%';
ALTER TABLE raw_orders SET CHANGE_TRACKING = TRUE;
SELECT * FROM raw_orders CHANGES(INFORMATION => DEFAULT) AT(OFFSET => -3600);
SELECT SYSTEM$STREAM_HAS_DATA('ORDERS_STREAM');
```

## Interview questions
**Q1. How does an UPDATE appear in a standard stream?**  
As a DELETE and an INSERT pair, both with METADATA$ISUPDATE = TRUE.

**Q2. When does a stream's offset advance?**  
When a DML statement that reads it commits.

**Q3. Why one stream per consumer?**  
Consuming advances the offset for everyone using that stream.

**Q4. What makes a stream stale?**  
Not consuming it within the table's retention (plus extension), so its offset is lost.

**Q5. Append-only vs standard?**  
Append-only tracks inserts only and is cheaper; standard tracks all DML.

## Quick quiz
1. An UPDATE shows in a standard stream as…
   - A) One UPDATE row
   - B) DELETE + INSERT pair
   - C) Nothing
   - D) Two UPDATEs

2. What moves a stream's offset forward?
   - A) A SELECT
   - B) Committed DML that reads it
   - C) SHOW STREAMS
   - D) A clone

3. Which stream type tracks inserts only on a table?
   - A) Standard
   - B) Append-only
   - C) Delta
   - D) Snapshot

<details><summary>Answers</summary>

1. **B**: Updates appear as a delete/insert pair with METADATA$ISUPDATE = TRUE.  
2. **B**: Only DML consuming the stream in a committed transaction.  
3. **B**: APPEND_ONLY = TRUE.  

</details>

## Official Snowflake docs
- [Introduction to streams](https://docs.snowflake.com/en/user-guide/streams-intro)
- [CHANGES clause](https://docs.snowflake.com/en/sql-reference/constructs/changes)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.