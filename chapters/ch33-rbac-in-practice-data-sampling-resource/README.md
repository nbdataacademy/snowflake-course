# Chapter 33 · RBAC in Practice, Data Sampling & Resource Monitors

*NB Data Academy · Snowflake Complete Course · Module 6: Data Sharing, Protection & Automation*

> Developer, QA and reader roles, sampling for fast tests, and a resource monitor that stops a runaway bill.

## After this chapter you can
- Build developer, QA and reader roles on top of SYSADMIN
- Sample tables with ROW (Bernoulli) and SYSTEM (block) sampling
- Create resource monitors with notify and suspend triggers
- Use budgets for serverless spend
- Benchmark queries fairly

## Key concepts
### Role design
- DEV: create in dev schemas
- QA: read dev, write test results
- READER: SELECT only
- All custom roles granted to SYSADMIN

### Sampling
- SAMPLE ROW (p) / BERNOULLI: each row with probability p%
- SAMPLE SYSTEM (p) / BLOCK: whole partitions, faster
- SEED (n) for repeatable samples
- SAMPLE (n ROWS) for a fixed count

### Resource monitors
- Created by ACCOUNTADMIN
- CREDIT_QUOTA per DAILY/WEEKLY/MONTHLY…
- Triggers: NOTIFY, SUSPEND (let queries finish), SUSPEND_IMMEDIATE
- Track warehouses only, not serverless

### Benchmark
- USE_CACHED_RESULT = FALSE
- Same warehouse size, run twice, compare Query Profile

## Command reference
```sql
SELECT * FROM orders SAMPLE ROW (10);
SELECT * FROM orders SAMPLE SYSTEM (10) SEED (42);
USE ROLE ACCOUNTADMIN;
CREATE OR REPLACE RESOURCE MONITOR rm_monthly WITH CREDIT_QUOTA = 100
  FREQUENCY = MONTHLY START_TIMESTAMP = IMMEDIATELY
  TRIGGERS ON 75 PERCENT DO NOTIFY
           ON 100 PERCENT DO SUSPEND
           ON 110 PERCENT DO SUSPEND_IMMEDIATE;
ALTER WAREHOUSE ETL_WH SET RESOURCE_MONITOR = rm_monthly;
```

## Interview questions
**Q1. SUSPEND vs SUSPEND_IMMEDIATE?**  
SUSPEND lets running queries finish; SUSPEND_IMMEDIATE cancels them.

**Q2. Do resource monitors cover Snowpipe or serverless tasks?**  
No; they track warehouses. Use budgets for serverless costs.

**Q3. ROW vs SYSTEM sampling?**  
ROW picks individual rows; SYSTEM picks whole blocks and is faster but less random.

**Q4. Who can create resource monitors?**  
ACCOUNTADMIN (others can be given MONITOR/MODIFY on them).

**Q5. How do you make a sample repeatable?**  
Add SEED (n) (also written REPEATABLE).

## Quick quiz
1. Which trigger action cancels running queries?
   - A) NOTIFY
   - B) SUSPEND
   - C) SUSPEND_IMMEDIATE
   - D) ALERT

2. Resource monitors track credits used by…
   - A) Warehouses
   - B) Snowpipe
   - C) Serverless tasks
   - D) Storage

3. Which sampling method is fastest on large tables?
   - A) ROW
   - B) BERNOULLI
   - C) SYSTEM / BLOCK
   - D) RANDOM()

<details><summary>Answers</summary>

1. **C**: SUSPEND_IMMEDIATE stops the warehouse and cancels queries.  
2. **A**: They don't cover serverless features; use budgets.  
3. **C**: Block sampling skips whole micro-partitions.  

</details>

## Official Snowflake docs
- [Working with resource monitors](https://docs.snowflake.com/en/user-guide/resource-monitors)
- [SAMPLE / TABLESAMPLE](https://docs.snowflake.com/en/sql-reference/constructs/sample)
- [Budgets](https://docs.snowflake.com/en/user-guide/budgets)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.