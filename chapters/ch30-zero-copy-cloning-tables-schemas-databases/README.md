# Chapter 30 · Zero-Copy Cloning: Tables, Schemas, Databases & SWAP

*NB Data Academy · Snowflake Complete Course · Module 6: Data Sharing, Protection & Automation*

> Clone a 10 TB production database for testing in seconds, paying for zero extra storage until something changes.

## After this chapter you can
- Clone tables, schemas and databases instantly
- Explain why a clone costs nothing until data changes
- Clone a point in the past with Time Travel
- Know what happens to grants, stages, pipes and tasks in a clone
- Promote a rebuilt table with ALTER TABLE … SWAP WITH

## Key concepts
### How it works
- A clone copies metadata and points at the same micro-partitions
- New or changed data in either object creates new partitions (billed)
- Clone and source are independent afterwards

### What clones
- Databases, schemas, tables, streams, tasks, stages (external), file formats, sequences
- Internal named stages' files are not cloned
- Cloned tasks are suspended

### Grants
- Cloning a database/schema copies grants on child objects
- COPY GRANTS keeps a table's grants on clone

### SWAP
- ALTER TABLE a SWAP WITH b exchanges names in one atomic step

## Command reference
```sql
CREATE DATABASE dev_db CLONE prod_db;
CREATE SCHEMA sales_db.qa CLONE sales_db.core;
CREATE TABLE orders_1h_ago CLONE orders AT(OFFSET => -3600);
CREATE TABLE orders_copy CLONE orders COPY GRANTS;
ALTER TABLE orders_rebuilt SWAP WITH orders;
```

## Interview questions
**Q1. Does a clone double storage?**  
No; it shares partitions until either side changes.

**Q2. Can you clone data as it was yesterday?**  
Yes, combine CLONE with AT or BEFORE within the retention period.

**Q3. What happens to tasks in a cloned schema?**  
They're cloned in a suspended state.

**Q4. What does SWAP WITH do?**  
Atomically swaps the names (and contents) of two tables.

**Q5. Are privileges on the source table copied?**  
Not by default for a table clone; use COPY GRANTS. Child-object grants are copied when cloning a database or schema.

## Quick quiz
1. Right after cloning, extra storage used by the clone is…
   - A) Double
   - B) Zero
   - C) Half
   - D) 10%

2. Which statement exchanges two tables in one step?
   - A) RENAME BOTH
   - B) SWAP WITH
   - C) EXCHANGE
   - D) MERGE

3. Tasks inside a cloned schema start…
   - A) Running
   - B) Suspended
   - C) Deleted
   - D) Failed

<details><summary>Answers</summary>

1. **B**: The clone shares the source's micro-partitions.  
2. **B**: ALTER TABLE a SWAP WITH b.  
3. **B**: Cloned tasks are suspended until you resume them.  

</details>

## Official Snowflake docs
- [Cloning considerations](https://docs.snowflake.com/en/user-guide/object-clone)
- [CREATE … CLONE](https://docs.snowflake.com/en/sql-reference/sql/create-clone)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.