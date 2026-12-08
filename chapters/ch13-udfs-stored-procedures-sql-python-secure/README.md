# Chapter 13 · UDFs & Stored Procedures: SQL, Python & Secure Functions

*NB Data Academy · Snowflake Complete Course · Module 2: Access Management & Snowflake Objects*

> A UDF returns a value inside your query. A stored procedure runs a whole job. Know which to reach for.

## After this chapter you can
- Write SQL and Python scalar UDFs
- Return a table from a UDTF
- Write a stored procedure in Snowflake Scripting
- Choose caller's rights or owner's rights
- Hide logic with secure UDFs and procedures

## Key concepts
### UDF
- Used inside SELECT like a built-in function
- Languages: SQL, Python, Java, JavaScript, Scala
- Scalar (one value per row) or tabular (UDTF, returns rows)
- Cannot run DDL/DML

### Stored procedure
- Called with CALL; can run DDL/DML and loops
- EXECUTE AS OWNER (default) or CALLER
- Languages: SQL (Snowflake Scripting), Python, Java, JavaScript, Scala

### Secure
- CREATE SECURE FUNCTION / PROCEDURE hides the body from non-owners
- May disable some optimisations

## Command reference
```sql
CREATE OR REPLACE FUNCTION net_price(price NUMBER(10,2), disc NUMBER(5,2))
  RETURNS NUMBER(10,2) AS 'price * (1 - disc / 100)';
CREATE OR REPLACE FUNCTION slugify(s STRING) RETURNS STRING
  LANGUAGE PYTHON RUNTIME_VERSION = '3.11' HANDLER = 'slug'
AS $$
def slug(s):
    return s.lower().replace(' ', '-')
$$;
CREATE OR REPLACE PROCEDURE purge_old(days INT) RETURNS STRING LANGUAGE SQL
  EXECUTE AS OWNER AS
$$ BEGIN
  DELETE FROM events WHERE event_ts < DATEADD(day, -1 * :days, CURRENT_TIMESTAMP());
  RETURN 'done';
END; $$;
CALL purge_old(30);
```

## Interview questions
**Q1. Can a UDF insert rows into a table?**  
No; use a stored procedure for DDL/DML.

**Q2. What's the difference between owner's and caller's rights?**  
Owner's rights run with the owner role's privileges; caller's rights run with the caller's privileges and session.

**Q3. What is a UDTF?**  
A user-defined table function that returns rows; used with TABLE().

**Q4. Why make a UDF secure?**  
To hide its definition and internals from users who aren't the owner.

**Q5. How do you reference an argument inside a SQL statement in Snowflake Scripting?**  
Prefix it with a colon, e.g. :days.

## Quick quiz
1. Which can run DELETE and CREATE statements?
   - A) Scalar UDF
   - B) UDTF
   - C) Stored procedure
   - D) Secure view

2. A stored procedure is run with…
   - A) SELECT
   - B) CALL
   - C) EXECUTE TASK
   - D) RUN

3. Which keyword hides a function's body from other roles?
   - A) PRIVATE
   - B) SECURE
   - C) HIDDEN
   - D) MASKED

<details><summary>Answers</summary>

1. **C**: Stored procedures can run DDL and DML; UDFs can't.  
2. **B**: CALL procedure_name(args).  
3. **B**: CREATE SECURE FUNCTION hides the definition from non-owners.  

</details>

## Official Snowflake docs
- [User-defined functions overview](https://docs.snowflake.com/en/developer-guide/udf/udf-overview)
- [Stored procedures overview](https://docs.snowflake.com/en/developer-guide/stored-procedure/stored-procedures-overview)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.