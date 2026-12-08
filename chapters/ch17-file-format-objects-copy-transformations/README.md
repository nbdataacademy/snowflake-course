# Chapter 17 · File Format Objects & COPY Transformations

*NB Data Academy · Snowflake Complete Course · Module 3: Data Movement: Loading & Unloading*

> You can reorder, cast and enrich columns while you load. No staging table needed.

## After this chapter you can
- Create CSV, JSON and Parquet file formats
- Query staged files before loading them
- Reorder, cast and skip columns with a COPY transformation
- Add the source file name and load time to every row
- Load by column name with MATCH_BY_COLUMN_NAME

## Key concepts
### Useful CSV options
- FIELD_DELIMITER, SKIP_HEADER, FIELD_OPTIONALLY_ENCLOSED_BY
- TRIM_SPACE, EMPTY_FIELD_AS_NULL, NULL_IF
- DATE_FORMAT / TIMESTAMP_FORMAT
- PARSE_HEADER = TRUE (with MATCH_BY_COLUMN_NAME)

### COPY transformation
- COPY INTO t (cols) FROM (SELECT $1, $3::NUMBER … FROM @stage)
- Allowed: reorder, omit, cast, simple functions, METADATA$ columns
- Not allowed: joins, GROUP BY, WHERE filters

### Options
- PATTERN = regex to pick files
- FILES = ('a.csv','b.csv')
- PURGE = TRUE deletes files after a successful load

## Command reference
```sql
CREATE OR REPLACE FILE FORMAT pipe_ff TYPE = CSV FIELD_DELIMITER = '|'
  SKIP_HEADER = 1 TRIM_SPACE = TRUE EMPTY_FIELD_AS_NULL = TRUE;
SELECT t.$1, t.$2, METADATA$FILENAME
FROM @orders_stage (FILE_FORMAT => 'pipe_ff') t LIMIT 10;
COPY INTO orders (order_id, amount, src_file, loaded_at)
  FROM (SELECT $1, $3::NUMBER(10,2), METADATA$FILENAME, CURRENT_TIMESTAMP()
        FROM @orders_stage)
  FILE_FORMAT = (FORMAT_NAME = 'pipe_ff') PATTERN = '.*orders.*';
```

## Interview questions
**Q1. Can you filter rows with WHERE in a COPY transformation?**  
No; transformations can reorder, cast and compute columns, but not filter, join or aggregate.

**Q2. How do you see a file's contents before loading?**  
SELECT $1, $2 … FROM @stage (FILE_FORMAT => 'fmt').

**Q3. What does PURGE = TRUE do?**  
Deletes staged files after they load successfully.

**Q4. What is MATCH_BY_COLUMN_NAME?**  
Loads columns by matching names in the file to table columns, for Parquet, JSON, CSV with headers and more.

**Q5. Why use a named file format?**  
One reusable definition for stages and COPY commands.

## Quick quiz
1. Which is NOT allowed in a COPY transformation?
   - A) Casting
   - B) Reordering
   - C) JOIN
   - D) METADATA$FILENAME

2. Which column gives the source file name while loading?
   - A) $FILE
   - B) METADATA$FILENAME
   - C) FILE_NAME()
   - D) SRC$PATH

3. Which COPY option deletes files after a successful load?
   - A) FORCE
   - B) PURGE
   - C) REMOVE
   - D) CLEAN

<details><summary>Answers</summary>

1. **C**: COPY transformations support simple SELECT logic only; no joins.  
2. **B**: METADATA$FILENAME holds the staged file path.  
3. **B**: PURGE = TRUE removes loaded files from the stage.  

</details>

## Official Snowflake docs
- [CREATE FILE FORMAT](https://docs.snowflake.com/en/sql-reference/sql/create-file-format)
- [Transforming data during a load](https://docs.snowflake.com/en/user-guide/data-load-transform)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.