# Chapter 39 · Capstone 2: Silver Automation with Streams, Tasks, MERGE

*NB Data Academy · Snowflake Complete Course · Module 8: Capstone: Medallion Pipeline + AI*

> Silver is where messy data becomes trustworthy: typed, deduplicated and updated automatically every few minutes.

## After this chapter you can
- Parse Bronze JSON into typed Silver tables
- Deduplicate and upsert with MERGE from a stream
- Automate with triggered tasks and a task graph
- Add data-quality checks and a quarantine table
- Compare streams + tasks with dynamic tables

## Key concepts
### Silver rules
- Typed columns, one row per business key
- Deduplicate with QUALIFY ROW_NUMBER() = 1
- Quarantine rows that fail checks

### Automation
- Stream on Bronze → triggered task → MERGE into Silver
- Or a dynamic table with TARGET_LAG
- Finalizer task for alerts / audit

### Quality checks
- NOT NULL keys, valid dates, positive amounts
- Count in vs count out per run

## Command reference
```sql
MERGE INTO silver.orders t
USING (
  SELECT v:order_id::NUMBER AS order_id, v:customer_id::NUMBER AS customer_id,
         v:amount::NUMBER(10,2) AS amount,
         v:status::STRING AS status, v:updated_at::TIMESTAMP_NTZ AS updated_at
  FROM bronze.orders_raw_stream
  QUALIFY ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY updated_at DESC) = 1) s
ON t.order_id = s.order_id
WHEN MATCHED AND s.updated_at > t.updated_at THEN
  UPDATE SET customer_id = s.customer_id, amount = s.amount,
             status = s.status, updated_at = s.updated_at
WHEN NOT MATCHED THEN INSERT (order_id, customer_id, amount, status, updated_at)
  VALUES (s.order_id, s.customer_id, s.amount, s.status, s.updated_at);
```

## Interview questions
**Q1. Why MERGE instead of INSERT in Silver?**  
Records can arrive again with updates; MERGE upserts on the business key.

**Q2. How do you deduplicate before MERGE?**  
QUALIFY ROW_NUMBER() OVER (PARTITION BY key ORDER BY updated_at DESC) = 1.

**Q3. Streams + tasks or dynamic tables?**  
Dynamic tables are declarative with a target lag; streams + tasks give full control of procedural logic.

**Q4. What is a quarantine table?**  
A table for rows that fail quality checks, kept for review instead of dropped.

**Q5. How does a triggered task save money?**  
It runs only when the stream has data, not on a fixed schedule.

## Quick quiz
1. Which clause keeps one row per key after ROW_NUMBER()?
   - A) HAVING
   - B) QUALIFY
   - C) WHERE
   - D) LIMIT

2. Which statement upserts into Silver in one step?
   - A) INSERT
   - B) MERGE
   - C) COPY
   - D) SWAP

3. Declarative alternative to streams + tasks?
   - A) Materialized views
   - B) Dynamic tables
   - C) External tables
   - D) Shares

<details><summary>Answers</summary>

1. **B**: QUALIFY filters on window function results.  
2. **B**: MERGE handles matched updates and new inserts.  
3. **B**: Dynamic tables refresh automatically to a target lag.  

</details>

## Official Snowflake docs
- [MERGE](https://docs.snowflake.com/en/sql-reference/sql/merge)
- [Dynamic tables](https://docs.snowflake.com/en/user-guide/dynamic-tables-intro)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.