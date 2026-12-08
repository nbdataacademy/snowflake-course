# Chapter 16 · Snowflake Stages Deep Dive: User, Table, Named & External

*NB Data Academy · Snowflake Complete Course · Module 3: Data Movement: Loading & Unloading*

> @~, @%orders and @my_stage look alike but behave very differently. Here's every stage type in one place.

## After this chapter you can
- Tell user, table and named internal stages apart
- Create external stages on cloud storage
- Upload files with PUT from SnowSQL or Snowflake CLI
- List, query and remove staged files
- Use directory tables to catalogue files

## Key concepts
### Internal stages
- User stage @~ : one per user, private
- Table stage @%table : one per table
- Named stage @name : a schema object you can grant on

### External stages
- Point to S3, Azure Blob/ADLS or GCS
- Secure them with a storage integration (no keys in SQL)

### Moving files
- PUT uploads local files (SnowSQL / Snowflake CLI / drivers, not Workspaces)
- Snowsight can upload files to a stage from the UI
- GET downloads; REMOVE deletes

### Directory tables
- DIRECTORY = (ENABLE = TRUE) catalogues files
- Query with SELECT * FROM DIRECTORY(@stage)

## Command reference
```sql
LIST @~;                 -- user stage
LIST @%orders;           -- table stage
CREATE STAGE IF NOT EXISTS raw_int_stage DIRECTORY = (ENABLE = TRUE);
-- from SnowSQL or Snowflake CLI (snow sql), not Workspaces:
PUT file:///tmp/orders_*.csv @raw_int_stage AUTO_COMPRESS = TRUE;
ALTER STAGE raw_int_stage REFRESH;
SELECT * FROM DIRECTORY(@raw_int_stage);
REMOVE @raw_int_stage PATTERN = '.*2025.*';
```

## Interview questions
**Q1. Name the three internal stage types.**  
User (@~), table (@%table) and named (@stage).

**Q2. Can you grant privileges on a table stage?**  
No; only named stages are securable objects you can grant on.

**Q3. Where can you run PUT?**  
From SnowSQL, Snowflake CLI or a driver; not from Workspaces or the web UI query editor.

**Q4. Why use a storage integration with an external stage?**  
It delegates authentication to a cloud IAM identity, so no secrets live in SQL.

**Q5. What is a directory table?**  
A file catalogue on a stage that you query like a table.

## Quick quiz
1. Which symbol refers to your user stage?
   - A) @%
   - B) @~
   - C) @@
   - D) @!

2. PUT can't be run from which of these?
   - A) SnowSQL
   - B) Snowflake CLI
   - C) Workspaces
   - D) Python connector

3. Which stage type can be granted to other roles?
   - A) User stage
   - B) Table stage
   - C) Named stage
   - D) None

<details><summary>Answers</summary>

1. **B**: @~ is the current user's stage; @%name is a table stage.  
2. **C**: PUT needs local file access, so it runs from clients, not the browser query editor.  
3. **C**: Named stages are schema objects with grants.  

</details>

## Official Snowflake docs
- [CREATE STAGE](https://docs.snowflake.com/en/sql-reference/sql/create-stage)
- [PUT](https://docs.snowflake.com/en/sql-reference/sql/put)
- [Directory tables](https://docs.snowflake.com/en/user-guide/data-load-dirtables)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.