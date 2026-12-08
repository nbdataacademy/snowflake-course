# Chapter 07 · Scale Up vs Scale Out: Resizing & Multi-Cluster Warehouses

*NB Data Academy · Snowflake Complete Course · Module 1: Snowflake Architecture & Performance Management*

> Slow query? Scale up. Long queue? Scale out. Mixing them up is the most expensive mistake in Snowflake.

## After this chapter you can
- Tell a performance problem from a concurrency problem
- Resize a warehouse and know what happens to running queries
- Spot spilling to local and remote storage in Query Profile
- Scale out with multi-cluster MIN/MAX and scale back in
- Prove the change with QUERY_HISTORY numbers

## Key concepts
### Scale up (resize)
- Fixes slow, complex queries and spilling
- ALTER WAREHOUSE … SET WAREHOUSE_SIZE
- Running queries finish on the old size
- Scale down again when the job ends

### Scale out (multi-cluster)
- Fixes queuing from many concurrent users
- Enterprise edition or higher
- Clusters start and stop automatically between MIN and MAX

### Signals
- BYTES_SPILLED_TO_REMOTE_STORAGE > 0 → scale up
- QUEUED_OVERLOAD_TIME high → scale out
- Linear rule: double size ≈ half time for big scans (not for tiny queries)

## Command reference
```sql
ALTER WAREHOUSE REPORT_WH SET WAREHOUSE_SIZE = 'LARGE';
ALTER WAREHOUSE REPORT_WH SET MIN_CLUSTER_COUNT = 1 MAX_CLUSTER_COUNT = 4
  SCALING_POLICY = 'STANDARD';
SELECT query_id, warehouse_size, total_elapsed_time/1000 AS secs,
       bytes_spilled_to_local_storage, bytes_spilled_to_remote_storage, queued_overload_time
FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE start_time >= DATEADD(day, -7, CURRENT_TIMESTAMP())
ORDER BY bytes_spilled_to_remote_storage DESC LIMIT 20;
```

## Interview questions
**Q1. A single report takes 20 minutes and spills to remote storage. Fix?**  
Scale up: a larger warehouse has more memory and local disk, so it spills less.

**Q2. 200 analysts log in at 9 a.m. and queries queue. Fix?**  
Scale out with a multi-cluster warehouse.

**Q3. Does a bigger warehouse speed up a 1-second query?**  
Rarely; small queries can't use the extra nodes, so you just pay more.

**Q4. What happens to queued queries when you resize?**  
They run on the new size once it's provisioned.

**Q5. What is scale in?**  
Multi-cluster warehouses shutting down extra clusters when load drops.

## Quick quiz
1. Queries spill to remote storage. Best first move?
   - A) Scale out
   - B) Scale up
   - C) Add a clone
   - D) Disable cache

2. Multi-cluster warehouses mainly solve…
   - A) Slow single queries
   - B) Concurrency queuing
   - C) Storage cost
   - D) Login errors

3. Which edition is the minimum for multi-cluster warehouses?
   - A) Standard
   - B) Enterprise
   - C) Business Critical
   - D) VPS

<details><summary>Answers</summary>

1. **B**: Spilling means not enough memory: a larger size helps.  
2. **B**: Extra clusters run more queries at the same time.  
3. **B**: Multi-cluster warehouses need Enterprise edition or higher.  

</details>

## Official Snowflake docs
- [Working with warehouses](https://docs.snowflake.com/en/user-guide/warehouses-tasks)
- [Multi-cluster warehouses](https://docs.snowflake.com/en/user-guide/warehouses-multicluster)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.