# Chapter 18 · COPY INTO Error Handling: ON_ERROR, SIZE_LIMIT & FORCE

*NB Data Academy · Snowflake Complete Course · Module 3: Data Movement: Loading & Unloading*

> One bad row shouldn't stop a 10-million-row load. And FORCE = TRUE shouldn't double your revenue. Master the COPY options.

## After this chapter you can
- Choose ON_ERROR: ABORT_STATEMENT, CONTINUE or SKIP_FILE
- Cap a load with SIZE_LIMIT
- Show only failed files with RETURN_FAILED_ONLY
- Handle long strings with ENFORCE_LENGTH and TRUNCATECOLUMNS
- Use FORCE and LOAD_UNCERTAIN_FILES safely

## Key concepts
### ON_ERROR
- ABORT_STATEMENT: default for bulk COPY
- CONTINUE: skip bad rows, load the rest
- SKIP_FILE / SKIP_FILE_n / 'SKIP_FILE_n%': skip whole files
- Snowpipe default: SKIP_FILE

### Other options
- SIZE_LIMIT: stop after about N bytes (at least one file loads)
- RETURN_FAILED_ONLY = TRUE: shorter result
- TRUNCATECOLUMNS = TRUE (= ENFORCE_LENGTH = FALSE): cut long strings

### Reloading
- FORCE = TRUE reloads every file → duplicates
- LOAD_UNCERTAIN_FILES = TRUE: retry files older than 64 days' metadata

## Command reference
```sql
COPY INTO orders FROM @orders_stage ON_ERROR = CONTINUE;
COPY INTO orders FROM @orders_stage ON_ERROR = 'SKIP_FILE_10%';
COPY INTO orders FROM @orders_stage SIZE_LIMIT = 50000000 RETURN_FAILED_ONLY = TRUE;
COPY INTO orders FROM @orders_stage TRUNCATECOLUMNS = TRUE;
COPY INTO orders FROM @orders_stage FORCE = TRUE;  -- loads duplicates!
```

## Interview questions
**Q1. Default ON_ERROR for COPY INTO vs Snowpipe?**  
ABORT_STATEMENT for bulk COPY; SKIP_FILE for Snowpipe.

**Q2. Risk of FORCE = TRUE?**  
It reloads files already loaded, creating duplicate rows.

**Q3. What does SIZE_LIMIT do?**  
Stops loading new files once the bytes loaded pass the limit; at least one file is always loaded.

**Q4. ENFORCE_LENGTH vs TRUNCATECOLUMNS?**  
Opposites: ENFORCE_LENGTH = TRUE errors on long strings; TRUNCATECOLUMNS = TRUE truncates them.

**Q5. When use LOAD_UNCERTAIN_FILES?**  
When files are older than the 64-day load metadata and you need COPY to decide whether they're new.

## Quick quiz
1. Default ON_ERROR for a bulk COPY INTO?
   - A) CONTINUE
   - B) SKIP_FILE
   - C) ABORT_STATEMENT
   - D) IGNORE

2. Which option reloads files even if already loaded?
   - A) PURGE
   - B) FORCE
   - C) REFRESH
   - D) REPLACE

3. Snowpipe's default ON_ERROR is…
   - A) ABORT_STATEMENT
   - B) SKIP_FILE
   - C) CONTINUE
   - D) RETRY

<details><summary>Answers</summary>

1. **C**: Bulk loading aborts on the first error by default.  
2. **B**: FORCE = TRUE ignores load metadata, risking duplicates.  
3. **B**: Snowpipe skips a file that has errors by default.  

</details>

## Official Snowflake docs
- [COPY INTO <table>](https://docs.snowflake.com/en/sql-reference/sql/copy-into-table)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.