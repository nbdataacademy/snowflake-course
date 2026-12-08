# Chapter 09 · Micro-Partitions, Pruning & Clustering Keys Explained

*NB Data Academy · Snowflake Complete Course · Module 1: Snowflake Architecture & Performance Management*

> Snowflake can skip 99% of a 10 TB table without an index. Here's the metadata trick behind it.

## After this chapter you can
- Explain micro-partitions and their per-column metadata
- Read partition pruning in Query Profile
- Measure clustering with SYSTEM$CLUSTERING_INFORMATION
- Decide when a clustering key is worth its cost
- Monitor automatic clustering credits

## Key concepts
### Micro-partitions
- 50–500 MB of uncompressed data each, stored compressed and columnar
- Immutable: changes write new partitions
- Metadata per column: min, max, distinct count, nulls

### Pruning
- Filters are checked against min/max to skip partitions
- Query Profile: 'Partitions scanned' vs 'Partitions total'

### Clustering keys
- Worth it for very large tables (multi-TB) filtered on the same columns
- Automatic Clustering runs serverless and costs credits
- Choose low-to-medium cardinality columns, at most 3–4

## Command reference
```sql
SELECT SYSTEM$CLUSTERING_INFORMATION('SALES', '(sale_date)');
ALTER TABLE sales CLUSTER BY (sale_date, region);
ALTER TABLE sales SUSPEND RECLUSTER;
ALTER TABLE sales RESUME RECLUSTER;
SELECT * FROM TABLE(INFORMATION_SCHEMA.AUTOMATIC_CLUSTERING_HISTORY(
  DATE_RANGE_START => DATEADD('day', -7, CURRENT_TIMESTAMP()), TABLE_NAME => 'SALES'));
```

## Interview questions
**Q1. How big is a micro-partition?**  
Between 50 and 500 MB of uncompressed data, stored compressed.

**Q2. How does Snowflake prune without indexes?**  
It compares query filters with each partition's min/max metadata and skips partitions that can't match.

**Q3. What is clustering depth?**  
The average number of overlapping partitions for a value; lower is better.

**Q4. When should you not add a clustering key?**  
Small tables, tables that change constantly, or when queries don't filter on the key.

**Q5. Is automatic clustering free?**  
No; it uses serverless credits and can add storage.

## Quick quiz
1. Micro-partitions hold how much uncompressed data each?
   - A) 1–10 MB
   - B) 50–500 MB
   - C) 1–2 GB
   - D) 10 GB

2. Which function reports how well a table is clustered?
   - A) SYSTEM$PIPE_STATUS
   - B) SYSTEM$CLUSTERING_INFORMATION
   - C) GET_DDL
   - D) RESULT_SCAN

3. Skipping micro-partitions using metadata is called…
   - A) Spilling
   - B) Pruning
   - C) Caching
   - D) Flattening

<details><summary>Answers</summary>

1. **B**: Each micro-partition holds 50–500 MB before compression.  
2. **B**: It returns depth, overlaps and a partition histogram.  
3. **B**: Pruning reads only partitions whose min/max can match the filter.  

</details>

## Official Snowflake docs
- [Micro-partitions & data clustering](https://docs.snowflake.com/en/user-guide/tables-clustering-micropartitions)
- [Clustering keys](https://docs.snowflake.com/en/user-guide/tables-clustering-keys)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.