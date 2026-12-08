# Chapter 06 · Workload Isolation with Dedicated Virtual Warehouses

*NB Data Academy · Snowflake Complete Course · Module 1: Snowflake Architecture & Performance Management*

> ETL, dashboards and data science on one warehouse? That's how a 2 a.m. load ends up slowing the CEO's 9 a.m. dashboard.

## After this chapter you can
- Explain why one shared warehouse causes queues and surprise bills
- Design a warehouse per workload: loading, BI, data science, ad hoc
- Grant each team USAGE only on its own warehouse
- Set timeouts so a runaway query can't burn credits all night
- Read WAREHOUSE_LOAD_HISTORY to spot queuing

## Key concepts
### Why isolate
- Workloads stop competing for the same compute
- Each team's cost is visible per warehouse
- Size and suspend each warehouse for its own pattern

### Typical layout
- LOAD_WH: medium, short auto-suspend, runs on schedule
- BI_WH: small, multi-cluster for concurrency
- DS_WH: larger or Snowpark-optimized for heavy jobs
- DEV_WH: X-Small with strict timeouts

### Guard rails
- STATEMENT_TIMEOUT_IN_SECONDS caps query run time
- STATEMENT_QUEUED_TIMEOUT_IN_SECONDS caps waiting time
- One resource monitor per warehouse

## Command reference
```sql
CREATE WAREHOUSE IF NOT EXISTS LOAD_WH WAREHOUSE_SIZE = 'MEDIUM'
  AUTO_SUSPEND = 60 AUTO_RESUME = TRUE INITIALLY_SUSPENDED = TRUE;
CREATE WAREHOUSE IF NOT EXISTS BI_WH WAREHOUSE_SIZE = 'SMALL'
  AUTO_SUSPEND = 300 AUTO_RESUME = TRUE INITIALLY_SUSPENDED = TRUE;
GRANT USAGE ON WAREHOUSE BI_WH TO ROLE ANALYST;
ALTER WAREHOUSE LOAD_WH SET STATEMENT_TIMEOUT_IN_SECONDS = 3600;
SELECT warehouse_name, AVG(avg_running) AS running, AVG(avg_queued_load) AS queued
FROM SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_LOAD_HISTORY
WHERE start_time >= DATEADD(day, -7, CURRENT_TIMESTAMP()) GROUP BY 1;
```

## Interview questions
**Q1. Why give BI and ETL separate warehouses?**  
So heavy loads don't queue dashboard queries, and each can be sized, scheduled and costed separately.

**Q2. How do you stop a team from using another team's warehouse?**  
Grant USAGE on each warehouse only to that team's role.

**Q3. What does STATEMENT_TIMEOUT_IN_SECONDS do?**  
Cancels any statement that runs longer than the limit.

**Q4. Which view shows queuing on a warehouse?**  
WAREHOUSE_LOAD_HISTORY (AVG_QUEUED_LOAD).

**Q5. Does separating warehouses copy the data?**  
No. All warehouses read the same single copy in storage.

## Quick quiz
1. Do two warehouses querying one table need two copies of the data?
   - A) Yes, always
   - B) No, they share it
   - C) Only for Gen2
   - D) Only for clones

2. Which parameter cancels queries that run too long?
   - A) AUTO_SUSPEND
   - B) STATEMENT_TIMEOUT_IN_SECONDS
   - C) MAX_CLUSTER_COUNT
   - D) QUERY_TAG

3. Which privilege lets a role run queries on a warehouse?
   - A) OWNERSHIP
   - B) USAGE
   - C) MONITOR
   - D) OPERATE

<details><summary>Answers</summary>

1. **B**: Storage is shared; each warehouse is just compute.  
2. **B**: STATEMENT_TIMEOUT_IN_SECONDS sets the maximum run time.  
3. **B**: USAGE allows using the warehouse to run queries; OPERATE allows starting and stopping it.  

</details>

## Official Snowflake docs
- [Warehouse considerations](https://docs.snowflake.com/en/user-guide/warehouses-considerations)
- [WAREHOUSE_LOAD_HISTORY](https://docs.snowflake.com/en/sql-reference/account-usage/warehouse_load_history)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.