# Chapter 28 · Time Travel: AT, BEFORE, UNDROP & Retention Periods

*NB Data Academy · Snowflake Complete Course · Module 6: Data Sharing, Protection & Automation*

> Someone ran DELETE without a WHERE clause. With Time Travel, that's a 30-second fix, not a career-ending incident.

## After this chapter you can
- Query a table as it was minutes or days ago
- Restore data with AT, BEFORE and a clone
- Bring back dropped tables, schemas and databases with UNDROP
- Set DATA_RETENTION_TIME_IN_DAYS at each level
- Weigh retention against storage cost

## Key concepts
### Retention
- Default 1 day for all editions
- Up to 90 days for permanent objects on Enterprise+
- Transient & temporary: 0 or 1 day
- Set on account, database, schema or table

### Query the past
- AT(OFFSET => -seconds)
- AT(TIMESTAMP => ts)
- BEFORE(STATEMENT => 'query_id')

### Restore
- CREATE TABLE t_restored CLONE t BEFORE(STATEMENT => …)
- INSERT back only the deleted rows
- UNDROP TABLE / SCHEMA / DATABASE

### Cost
- Changed and deleted data is kept as Time Travel bytes
- Longer retention = more storage

## Command reference
```sql
ALTER TABLE orders SET DATA_RETENTION_TIME_IN_DAYS = 30;  -- >1 day: Enterprise+
SELECT * FROM orders AT(OFFSET => -60 * 10);
SELECT * FROM orders AT(TIMESTAMP => '2026-12-08 09:00:00'::TIMESTAMP_LTZ);
SELECT * FROM orders BEFORE(STATEMENT => '<query_id>');
CREATE TABLE orders_restored CLONE orders BEFORE(STATEMENT => '<query_id>');
DROP TABLE orders;
UNDROP TABLE orders;
```

## Interview questions
**Q1. What's the maximum Time Travel retention?**  
90 days, for permanent objects on Enterprise edition or higher.

**Q2. AT vs BEFORE?**  
AT includes changes made by the statement or at the point given; BEFORE returns data just before it.

**Q3. How do you recover a table after DELETE without WHERE?**  
Clone it with BEFORE(STATEMENT => the DELETE's query ID), or insert the missing rows from that point.

**Q4. What happens if you UNDROP a table whose name is now used?**  
It fails; rename the existing table first.

**Q5. Does Time Travel cost anything?**  
Yes, storage for the historical data kept.

## Quick quiz
1. Default Time Travel retention for a new table?
   - A) 0 days
   - B) 1 day
   - C) 7 days
   - D) 90 days

2. Which clause returns data just before a given query ran?
   - A) AT(OFFSET)
   - B) BEFORE(STATEMENT)
   - C) CHANGES
   - D) SAMPLE

3. Which command restores a dropped table?
   - A) RESTORE
   - B) UNDROP
   - C) ROLLBACK
   - D) RECOVER

<details><summary>Answers</summary>

1. **B**: The default DATA_RETENTION_TIME_IN_DAYS is 1.  
2. **B**: BEFORE(STATEMENT => 'query_id') excludes that query's changes.  
3. **B**: UNDROP TABLE works within the retention period.  

</details>

## Official Snowflake docs
- [Understanding & using Time Travel](https://docs.snowflake.com/en/user-guide/data-time-travel)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.