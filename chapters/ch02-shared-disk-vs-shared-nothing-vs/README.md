# Chapter 02 · Shared-Disk vs Shared-Nothing vs Snowflake 3-Layer Design

*NB Data Academy · Snowflake Complete Course · Module 1: Snowflake Architecture & Performance Management*

> Snowflake isn't shared-disk or shared-nothing. It takes the best part of each, and that's why storage and compute bill separately.

## After this chapter you can
- Explain shared-disk and shared-nothing, and the weakness of each
- Draw Snowflake's three layers and say what each one does
- Explain why storage and compute scale and bill separately
- Trace a query through the three layers
- Answer the classic architecture interview questions

## Key concepts
### Shared-disk vs shared-nothing
- Shared-disk: one central disk, all nodes read it → simple, but disk contention
- Shared-nothing: each node owns its slice → scales, but data must be redistributed
- Snowflake: central storage (like shared-disk) + MPP compute clusters (like shared-nothing)

### Layer 1 · Storage
- Data held in compressed, columnar micro-partitions in cloud object storage
- You pay per TB per month; you never manage files

### Layer 2 · Compute
- Virtual warehouses: independent MPP clusters
- Many warehouses read the same data without competing

### Layer 3 · Cloud services
- Authentication, access control, metadata, query optimisation, result cache
- Billed only when daily use exceeds 10% of daily warehouse credits

## Command reference
```sql
ALTER SESSION SET USE_CACHED_RESULT = FALSE;  -- honest timings
SELECT table_name, row_count, bytes
FROM INFORMATION_SCHEMA.TABLES
WHERE table_schema = CURRENT_SCHEMA();
ALTER WAREHOUSE NBDA_LEARN_WH SET WAREHOUSE_SIZE = 'SMALL';
ALTER WAREHOUSE NBDA_LEARN_WH SET WAREHOUSE_SIZE = 'XSMALL';
```

## Interview questions
**Q1. Is Snowflake shared-disk or shared-nothing?**  
Neither alone: a hybrid with central storage like shared-disk and MPP compute clusters like shared-nothing.

**Q2. Why can storage and compute scale independently?**  
Data sits in cloud object storage; warehouses are separate compute clusters that read it, so each is sized and billed on its own.

**Q3. What does the cloud services layer do?**  
Authentication, access control, metadata, query parsing and optimisation, and the result cache.

**Q4. When are cloud services credits billed?**  
Only for the part of daily cloud services use above 10% of that day's warehouse credits.

**Q5. Can two warehouses query the same table at the same time?**  
Yes. Both read the single copy in storage without slowing each other.

## Quick quiz
1. Which Snowflake layer handles query optimisation and access control?
   - A) Storage
   - B) Virtual warehouses
   - C) Cloud services
   - D) Client drivers

2. Cloud services credits are billed only above what share of daily warehouse use?
   - A) 1%
   - B) 5%
   - C) 10%
   - D) 25%

3. Snowflake's compute layer is made of…
   - A) Micro-partitions
   - B) Virtual warehouses
   - C) Stages
   - D) Shares

<details><summary>Answers</summary>

1. **C**: Cloud services handles authentication, access control, metadata and optimisation.  
2. **C**: The daily cloud services adjustment covers usage up to 10% of warehouse credits.  
3. **B**: Virtual warehouses are independent MPP compute clusters.  

</details>

## Official Snowflake docs
- [Key concepts & architecture](https://docs.snowflake.com/en/user-guide/intro-key-concepts)
- [Understanding compute cost](https://docs.snowflake.com/en/user-guide/cost-understanding-compute)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.