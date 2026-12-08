# Chapter 32 · Tasks & DAGs: CRON, Triggered & Serverless Tasks

*NB Data Academy · Snowflake Complete Course · Module 6: Data Sharing, Protection & Automation*

> Schedule it, chain it, or let new data trigger it. Snowflake tasks turn SQL into a self-running pipeline.

## After this chapter you can
- Create scheduled tasks with intervals and CRON
- Build a task graph (DAG) with AFTER and a finalizer
- Run tasks on a warehouse or serverless
- Trigger a task when a stream has data
- Monitor runs with TASK_HISTORY and handle failures

## Key concepts
### Compute
- User-managed: WAREHOUSE = …
- Serverless: omit WAREHOUSE; Snowflake sizes compute
- Serverless triggered tasks need TARGET_COMPLETION_INTERVAL

### Scheduling
- SCHEDULE = '5 MINUTES' or 'USING CRON 0 2 * * * UTC'
- Use UTC CRON to avoid daylight-saving surprises
- Triggered: WHEN SYSTEM$STREAM_HAS_DATA(…) with no schedule

### DAGs
- Root task has the schedule; children use AFTER
- Finalizer task runs at the end, even after failures
- Tasks are created suspended: resume children, then the root

### Operate
- EXECUTE TASK for a manual run
- TASK_HISTORY / Snowsight task graph view
- SUSPEND_TASK_AFTER_NUM_FAILURES stops a failing task

## Command reference
```sql
CREATE OR REPLACE TASK load_silver WAREHOUSE = ETL_WH
  SCHEDULE = 'USING CRON 0 2 * * * UTC' AS CALL sp_load_silver();
CREATE OR REPLACE TASK build_gold WAREHOUSE = ETL_WH
  AFTER load_silver AS CALL sp_build_gold();
CREATE OR REPLACE TASK on_new_orders TARGET_COMPLETION_INTERVAL = '15 MINUTES'
  WHEN SYSTEM$STREAM_HAS_DATA('ORDERS_STREAM')
  AS INSERT INTO orders_clean (order_id, amount)
     SELECT order_id, amount FROM orders_stream WHERE METADATA$ACTION = 'INSERT';
ALTER TASK build_gold RESUME;
ALTER TASK load_silver RESUME;
EXECUTE TASK load_silver;
SELECT name, state, scheduled_time, error_message
FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY()) ORDER BY scheduled_time DESC;
```

## Interview questions
**Q1. What state is a new task in?**  
Suspended; you must ALTER TASK … RESUME.

**Q2. Serverless vs user-managed tasks?**  
Serverless lets Snowflake size and bill compute per run; user-managed uses your warehouse.

**Q3. What is a triggered task?**  
A task with no schedule that runs when its stream has new data.

**Q4. How do you chain tasks?**  
Create children with AFTER parent_task to form a DAG with one root.

**Q5. Why use UTC in CRON?**  
Local time zones with daylight saving can make a run happen twice or be skipped.

## Quick quiz
1. A newly created task is…
   - A) Running
   - B) Suspended
   - C) Scheduled hourly
   - D) Failed

2. Which clause makes a task a child in a DAG?
   - A) CHILD OF
   - B) AFTER
   - C) THEN
   - D) DEPENDS ON

3. A serverless triggered task must set…
   - A) WAREHOUSE
   - B) TARGET_COMPLETION_INTERVAL
   - C) CRON
   - D) MAX_CLUSTER_COUNT

<details><summary>Answers</summary>

1. **B**: Tasks start suspended until resumed.  
2. **B**: AFTER predecessor_task.  
3. **B**: Snowflake sizes serverless triggered tasks to finish within this interval.  

</details>

## Official Snowflake docs
- [Introduction to tasks](https://docs.snowflake.com/en/user-guide/tasks-intro)
- [Triggered tasks](https://docs.snowflake.com/en/user-guide/tasks-triggered)
- [CREATE TASK](https://docs.snowflake.com/en/sql-reference/sql/create-task)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.