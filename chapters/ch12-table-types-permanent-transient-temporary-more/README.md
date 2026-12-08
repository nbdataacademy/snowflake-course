# Chapter 12 · Table Types: Permanent, Transient, Temporary & More

*NB Data Academy · Snowflake Complete Course · Module 2: Access Management & Snowflake Objects*

> Picking the wrong table type can quietly double your storage bill. Permanent, transient or temporary: here's when to use each.

## After this chapter you can
- Compare permanent, transient and temporary tables
- Know the Time Travel and Fail-safe each type gets
- Recognise external, hybrid, Iceberg and dynamic tables
- Create transient and temporary databases and schemas
- Pick the right type for staging, reporting and scratch work

## Key concepts
### Permanent
- Time Travel 1 day (up to 90 on Enterprise+)
- 7 days of Fail-safe
- Default for business data

### Transient
- Time Travel 0 or 1 day
- No Fail-safe → cheaper storage
- Good for staging / rebuildable data

### Temporary
- Exists only for the session
- Time Travel 0 or 1 day, no Fail-safe
- Invisible to other sessions

### Other types
- External: data stays in your cloud storage
- Hybrid: row-store for fast single-row lookups
- Apache Iceberg: open table format
- Dynamic: declarative, auto-refreshed results

## Command reference
```sql
CREATE TRANSIENT TABLE stg_orders (order_id NUMBER, amount NUMBER(10,2))
  DATA_RETENTION_TIME_IN_DAYS = 0;
CREATE TEMPORARY TABLE tmp_big_orders AS
  SELECT * FROM stg_orders WHERE amount > 100;
CREATE TRANSIENT SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS secure_core WITH MANAGED ACCESS;
SHOW TABLES LIKE '%ORDERS%';  -- 'kind' column shows the type
```

## Interview questions
**Q1. Which table type has Fail-safe?**  
Only permanent tables (7 days).

**Q2. When would you use a transient table?**  
For staging or data you can rebuild, to avoid Fail-safe storage cost.

**Q3. Can another session see my temporary table?**  
No; it's private to the session and dropped when it ends.

**Q4. What's the maximum Time Travel on a permanent table?**  
90 days on Enterprise edition or higher; 1 day on Standard.

**Q5. If a temporary table has the same name as a permanent one, which wins?**  
The temporary table, for that session.

## Quick quiz
1. Which table type has no Fail-safe but persists across sessions?
   - A) Permanent
   - B) Transient
   - C) Temporary
   - D) Hybrid

2. How long is Fail-safe for permanent tables?
   - A) 1 day
   - B) 7 days
   - C) 14 days
   - D) 90 days

3. A temporary table is dropped when…
   - A) The day ends
   - B) The session ends
   - C) The warehouse suspends
   - D) You log in again

<details><summary>Answers</summary>

1. **B**: Transient tables persist but skip Fail-safe.  
2. **B**: Fail-safe is a fixed 7 days after Time Travel ends.  
3. **B**: Temporary tables live only for the session that created them.  

</details>

## Official Snowflake docs
- [Temporary and transient tables](https://docs.snowflake.com/en/user-guide/tables-temp-transient)
- [CREATE TABLE](https://docs.snowflake.com/en/sql-reference/sql/create-table)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.