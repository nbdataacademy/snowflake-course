# Chapter 29 · Fail-safe Explained: 7-Day Recovery & Storage Cost

*NB Data Academy · Snowflake Complete Course · Module 6: Data Sharing, Protection & Automation*

> Fail-safe is not a backup you can use. Here's what it really protects, and what it quietly costs.

## After this chapter you can
- Explain where Fail-safe sits after Time Travel
- Know which table types have Fail-safe
- Understand why only Snowflake can recover Fail-safe data
- Measure Fail-safe bytes in TABLE_STORAGE_METRICS
- Cut cost with transient tables for rebuildable data

## Key concepts
### Facts
- 7 days, starts when Time Travel ends
- Permanent tables only; transient & temporary have none
- Not queryable by you; recovery only through Snowflake Support
- Best effort, for disasters, not daily mistakes

### Lifecycle
- Current data → Time Travel (0–90 days) → Fail-safe (7 days) → gone

### Cost
- Fail-safe bytes are billed storage
- High-churn tables can hold far more Fail-safe than live data
- Use transient tables for staging

## Command reference
```sql
SELECT table_name, active_bytes, time_travel_bytes, failsafe_bytes
FROM SNOWFLAKE.ACCOUNT_USAGE.TABLE_STORAGE_METRICS
WHERE table_catalog = 'SALES_DB' AND deleted = FALSE
ORDER BY failsafe_bytes DESC LIMIT 20;
CREATE TRANSIENT TABLE stg_events (event_id NUMBER, payload VARIANT);
```

## Interview questions
**Q1. Can you query Fail-safe data?**  
No; only Snowflake Support can recover it.

**Q2. How long is Fail-safe?**  
7 days for permanent tables.

**Q3. Do transient tables have Fail-safe?**  
No, which makes them cheaper for rebuildable data.

**Q4. When does Fail-safe start?**  
When the Time Travel retention period ends.

**Q5. Where do you see Fail-safe storage?**  
TABLE_STORAGE_METRICS (FAILSAFE_BYTES) in ACCOUNT_USAGE or INFORMATION_SCHEMA.

## Quick quiz
1. Who can recover data from Fail-safe?
   - A) Any ACCOUNTADMIN
   - B) Snowflake Support
   - C) The table owner
   - D) Nobody ever

2. Which table type has Fail-safe?
   - A) Temporary
   - B) Transient
   - C) Permanent
   - D) All

3. Fail-safe begins…
   - A) At table creation
   - B) When Time Travel ends
   - C) After a DROP only
   - D) Monthly

<details><summary>Answers</summary>

1. **B**: Fail-safe recovery is done by Snowflake, best effort.  
2. **C**: Only permanent tables get the 7-day Fail-safe.  
3. **B**: It follows the Time Travel period.  

</details>

## Official Snowflake docs
- [Understanding Fail-safe](https://docs.snowflake.com/en/user-guide/data-failsafe)
- [Data storage considerations](https://docs.snowflake.com/en/user-guide/tables-storage-considerations)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.