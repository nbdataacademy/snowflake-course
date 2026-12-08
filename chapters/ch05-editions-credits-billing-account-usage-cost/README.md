# Chapter 05 · Editions, Credits, Billing & ACCOUNT_USAGE Cost Audit

*NB Data Academy · Snowflake Complete Course · Module 1: Snowflake Architecture & Performance Management*

> Snowflake bills you for 3 things. Most surprise invoices come from the one nobody watches: idle warehouses.

## After this chapter you can
- Compare the editions and how they affect price per credit
- Explain warehouse, serverless and cloud services compute
- Work out storage cost from TB per month
- Audit credits with WAREHOUSE_METERING_HISTORY
- Find idle cost and set the first cost controls

## Key concepts
### What you pay for
- Compute: warehouses, serverless features, cloud services
- Storage: average TB per month
- Data transfer: moving data out of the region or cloud

### Credit price
- Depends on edition, cloud and region
- Capacity contracts are cheaper than on-demand

### ACCOUNT_USAGE (SNOWFLAKE db)
- WAREHOUSE_METERING_HISTORY: credits per warehouse per hour
- METERING_DAILY_HISTORY: billed credits incl. cloud services adjustment
- DATABASE_STORAGE_USAGE_HISTORY: storage per day
- Views lag by up to a few hours; keep 1 year of history

### First controls
- AUTO_SUSPEND = 60 on every warehouse
- Resource monitors on warehouses
- Budgets for serverless spend

## Command reference
```sql
USE ROLE ACCOUNTADMIN;
SELECT warehouse_name, ROUND(SUM(credits_used), 2) AS credits
FROM SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_METERING_HISTORY
WHERE start_time >= DATEADD(day, -30, CURRENT_TIMESTAMP())
GROUP BY 1 ORDER BY 2 DESC;
SELECT usage_date, credits_used_cloud_services,
       credits_adjustment_cloud_services, credits_billed
FROM SNOWFLAKE.ACCOUNT_USAGE.METERING_DAILY_HISTORY ORDER BY usage_date DESC;
```

## Interview questions
**Q1. What three things make up a Snowflake bill?**  
Compute, storage and data transfer.

**Q2. Why can't you see today's usage in ACCOUNT_USAGE immediately?**  
The views have latency of up to a few hours.

**Q3. What is idle cost?**  
Credits a warehouse used while running with no queries, e.g. waiting to auto-suspend.

**Q4. Does the price of a credit depend on the edition?**  
Yes, and also on the cloud provider and region.

**Q5. Which view shows the cloud services adjustment?**  
METERING_DAILY_HISTORY (CREDITS_ADJUSTMENT_CLOUD_SERVICES).

## Quick quiz
1. Which ACCOUNT_USAGE view shows credits per warehouse per hour?
   - A) QUERY_HISTORY
   - B) WAREHOUSE_METERING_HISTORY
   - C) LOGIN_HISTORY
   - D) TABLES

2. Which does NOT change the price of one credit?
   - A) Edition
   - B) Cloud provider
   - C) Region
   - D) Warehouse size

3. Snowflake storage is billed on…
   - A) Rows stored
   - B) Average TB per month
   - C) Files uploaded
   - D) Queries run

<details><summary>Answers</summary>

1. **B**: WAREHOUSE_METERING_HISTORY records hourly credits per warehouse.  
2. **D**: Size changes how many credits you use, not the price of each credit.  
3. **B**: Storage is charged on the average compressed TB stored per month.  

</details>

## Official Snowflake docs
- [Understanding overall cost](https://docs.snowflake.com/en/user-guide/cost-understanding-overall)
- [Snowflake editions](https://docs.snowflake.com/en/user-guide/intro-editions)
- [Exploring compute cost](https://docs.snowflake.com/en/user-guide/cost-exploring-compute)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.