# Chapter 19 · VALIDATION_MODE, VALIDATE() & Logging Rejected Records

*NB Data Academy · Snowflake Complete Course · Module 3: Data Movement: Loading & Unloading*

> Test a load before it touches your table, then keep every rejected row for the data owner to fix.

## After this chapter you can
- Dry-run a load with VALIDATION_MODE
- Return the errors from the last COPY with VALIDATE()
- Save rejected rows into an error table
- Check LOAD_HISTORY and COPY_HISTORY
- Follow data-loading best practices

## Key concepts
### VALIDATION_MODE (no data loaded)
- RETURN_n_ROWS: parse the first n rows
- RETURN_ERRORS: errors in all files
- RETURN_ALL_ERRORS: also errors from earlier partially loaded files
- Not supported with COPY transformations

### After the load
- VALIDATE(table, JOB_ID => '_last') returns rejected rows
- Store them with CREATE TABLE … AS SELECT

### History
- INFORMATION_SCHEMA.LOAD_HISTORY: 14 days, excludes Snowpipe
- COPY_HISTORY function / ACCOUNT_USAGE view includes Snowpipe

## Command reference
```sql
COPY INTO orders FROM @orders_stage VALIDATION_MODE = RETURN_10_ROWS;
COPY INTO orders FROM @orders_stage VALIDATION_MODE = RETURN_ERRORS;
COPY INTO orders FROM @orders_stage ON_ERROR = CONTINUE;
CREATE OR REPLACE TABLE orders_rejected AS
  SELECT * FROM TABLE(VALIDATE(orders, JOB_ID => '_last'));
SELECT file_name, status, row_count, error_count, first_error_message
FROM INFORMATION_SCHEMA.LOAD_HISTORY WHERE table_name = 'ORDERS';
```

## Interview questions
**Q1. Does VALIDATION_MODE load any data?**  
No; it only reports what would happen.

**Q2. How do you get rows rejected by the last COPY?**  
SELECT * FROM TABLE(VALIDATE(table, JOB_ID => '_last')).

**Q3. Can you use VALIDATION_MODE with a transformation SELECT?**  
No; it doesn't support COPY transformations.

**Q4. LOAD_HISTORY vs COPY_HISTORY?**  
LOAD_HISTORY (Information Schema) covers COPY for 14 days without Snowpipe; COPY_HISTORY includes Snowpipe.

**Q5. Why keep a rejected-records table?**  
So bad rows can be investigated and reloaded without blocking good data.

## Quick quiz
1. Which VALIDATION_MODE value parses only the first rows?
   - A) RETURN_ERRORS
   - B) RETURN_10_ROWS
   - C) RETURN_ALL
   - D) PREVIEW

2. Which function returns rows rejected by a past COPY?
   - A) VALIDATE
   - B) RESULT_SCAN
   - C) FLATTEN
   - D) INFER_SCHEMA

3. INFORMATION_SCHEMA.LOAD_HISTORY keeps how many days?
   - A) 1
   - B) 7
   - C) 14
   - D) 365

<details><summary>Answers</summary>

1. **B**: RETURN_n_ROWS validates the first n rows.  
2. **A**: VALIDATE(table, JOB_ID => …) returns the errors for that load.  
3. **C**: It covers the last 14 days.  

</details>

## Official Snowflake docs
- [VALIDATE](https://docs.snowflake.com/en/sql-reference/functions/validate)
- [LOAD_HISTORY view](https://docs.snowflake.com/en/sql-reference/info-schema/load_history)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.