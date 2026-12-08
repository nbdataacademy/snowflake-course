# Chapter 08 · Snowflake Caching: Result, Warehouse & Metadata Cache

*NB Data Academy · Snowflake Complete Course · Module 1: Snowflake Architecture & Performance Management*

> The fastest query is the one Snowflake doesn't run. Three caches, three different rules.

## After this chapter you can
- Explain the result, warehouse (local disk) and metadata caches
- List the conditions for reusing a cached result
- Turn the result cache off for honest benchmarks
- See cache hits in Query Profile and QUERY_HISTORY
- Balance auto-suspend against keeping the warehouse cache warm

## Key concepts
### Result cache (cloud services)
- Reused for 24 h; each reuse resets the clock, up to 31 days
- Needs identical query text and unchanged data
- Doesn't need a running warehouse
- Off for queries using functions evaluated at run time (e.g. RANDOM)

### Warehouse cache (local SSD)
- Holds table data read by recent queries
- Lost when the warehouse suspends
- Shown as 'Percentage scanned from cache'

### Metadata cache
- COUNT(*), MIN, MAX on columns answered from metadata
- No warehouse compute needed

## Command reference
```sql
ALTER SESSION SET USE_CACHED_RESULT = FALSE;  -- benchmark honestly
SELECT region, SUM(amount) FROM sales GROUP BY region;
ALTER SESSION SET USE_CACHED_RESULT = TRUE;
SELECT * FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()));
SELECT query_id, percentage_scanned_from_cache, total_elapsed_time
FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE start_time >= DATEADD(day, -1, CURRENT_TIMESTAMP()) ORDER BY start_time DESC;
```

## Interview questions
**Q1. How long is a query result cached?**  
24 hours, reset on each reuse, up to 31 days from first run.

**Q2. Why did my identical query not use the result cache?**  
The data changed, the text differs, it uses run-time functions, or USE_CACHED_RESULT is off.

**Q3. What clears the warehouse cache?**  
Suspending the warehouse.

**Q4. Does a result-cache hit use warehouse credits?**  
No; it's served by cloud services.

**Q5. Why does SELECT COUNT(*) return instantly on a big table?**  
It's answered from micro-partition metadata.

## Quick quiz
1. A cached query result is kept for 24 hours and at most…
   - A) 7 days
   - B) 14 days
   - C) 31 days
   - D) 90 days

2. Which cache is lost when a warehouse suspends?
   - A) Result cache
   - B) Warehouse cache
   - C) Metadata cache
   - D) All of them

3. Which setting stops result-cache reuse for a session?
   - A) AUTO_SUSPEND = 0
   - B) USE_CACHED_RESULT = FALSE
   - C) CACHE = OFF
   - D) QUERY_TAG = 'x'

<details><summary>Answers</summary>

1. **C**: Each reuse resets the 24-hour period, up to 31 days.  
2. **B**: The local disk cache lives on the warehouse's compute nodes.  
3. **B**: USE_CACHED_RESULT is a session/user/account parameter.  

</details>

## Official Snowflake docs
- [Using persisted query results](https://docs.snowflake.com/en/user-guide/querying-persisted-results)
- [Optimizing the warehouse cache](https://docs.snowflake.com/en/user-guide/performance-query-warehouse-cache)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.