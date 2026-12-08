# Chapter 03 · Virtual Warehouses, Sizes & Multi-Cluster Scaling Policies

*NB Data Academy · Snowflake Complete Course · Module 1: Snowflake Architecture & Performance Management*

> Bigger warehouse = faster query? Sometimes. More clusters = more users? Always. Knowing which one you need saves real money.

## After this chapter you can
- Pick a warehouse size and work out its credit cost
- Explain Gen1, Gen2 and Snowpark-optimized warehouses
- Set auto-suspend and auto-resume safely
- Configure multi-cluster MIN/MAX and choose a scaling policy
- Decide when to scale up and when to scale out

## Key concepts
### Sizes (standard, credits/hour)
- XS 1 · S 2 · M 4 · L 8 · XL 16 · 2XL 32 · 3XL 64 · 4XL 128 · 5XL 256 · 6XL 512
- Double the size ≈ double the credits per hour
- Gen2 warehouses: GENERATION = '2' (faster hardware, different rate)

### Auto-suspend / resume
- AUTO_SUSPEND in seconds; 60 is a common minimum
- AUTO_RESUME = TRUE wakes it on the next query
- Suspending clears the warehouse's local disk cache

### Multi-cluster (Enterprise+)
- MIN_CLUSTER_COUNT / MAX_CLUSTER_COUNT
- Maximized: MIN = MAX · Auto-scale: MIN < MAX
- STANDARD policy starts clusters at once to avoid queuing
- ECONOMY only starts a cluster if it stays busy about 6 minutes

### Up or out?
- Scale UP for slow, complex queries (or spilling)
- Scale OUT for many concurrent users (queuing)

## Command reference
```sql
CREATE WAREHOUSE IF NOT EXISTS LIVEOPS_WH
  WAREHOUSE_SIZE = 'SMALL' MIN_CLUSTER_COUNT = 1 MAX_CLUSTER_COUNT = 3
  SCALING_POLICY = 'STANDARD' AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE INITIALLY_SUSPENDED = TRUE;
ALTER WAREHOUSE LIVEOPS_WH SET WAREHOUSE_SIZE = 'MEDIUM';
CREATE WAREHOUSE IF NOT EXISTS GEN2_WH
  GENERATION = '2' WAREHOUSE_SIZE = 'XSMALL' INITIALLY_SUSPENDED = TRUE;
```

## Interview questions
**Q1. How many credits per hour does a Medium warehouse use?**  
4 credits per hour on a standard Gen1 warehouse.

**Q2. What is the difference between STANDARD and ECONOMY scaling?**  
STANDARD adds clusters as soon as queries queue; ECONOMY waits until there's enough work to keep a new cluster busy about 6 minutes, saving credits.

**Q3. When would you scale up instead of out?**  
When single queries are slow or spill to storage; scale out when many users queue.

**Q4. What does resizing do to running queries?**  
Running queries finish on the old size; new and queued queries use the new size.

**Q5. Which edition do multi-cluster warehouses need?**  
Enterprise or higher.

## Quick quiz
1. A Large standard warehouse uses how many credits per hour?
   - A) 4
   - B) 8
   - C) 16
   - D) 32

2. Many users wait in a queue on one warehouse. Best fix?
   - A) Scale up the size
   - B) Scale out (multi-cluster)
   - C) Turn off auto-resume
   - D) Use a bigger table

3. Which scaling policy favours saving credits over speed?
   - A) STANDARD
   - B) ECONOMY
   - C) MAXIMIZED
   - D) AUTO

<details><summary>Answers</summary>

1. **B**: XS 1, S 2, M 4, L 8: each size doubles the rate.  
2. **B**: Queuing is a concurrency problem; extra clusters serve more queries at once.  
3. **B**: ECONOMY starts a cluster only when it would stay busy for about 6 minutes.  

</details>

## Official Snowflake docs
- [Overview of warehouses](https://docs.snowflake.com/en/user-guide/warehouses-overview)
- [Multi-cluster warehouses](https://docs.snowflake.com/en/user-guide/warehouses-multicluster)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.