# Chapter 22 · Load & Query JSON: VARIANT, Paths & LATERAL FLATTEN

*NB Data Academy · Snowflake Complete Course · Module 4: Cloud & Semi-Structured Loading*

> Nested JSON with arrays inside arrays? Two tools solve it: colon paths and LATERAL FLATTEN.

## After this chapter you can
- Load raw JSON into a VARIANT column
- Read nested fields with colon and dot notation
- Explode arrays with LATERAL FLATTEN
- Walk every path with FLATTEN RECURSIVE
- Turn semi-structured data into typed columns

## Key concepts
### Load
- Table with one VARIANT column
- FILE_FORMAT = (TYPE = JSON STRIP_OUTER_ARRAY = TRUE) for a top-level array

### Query
- v:customer.name::STRING (colon, then dots)
- v:items[0]:sku for array elements
- Field names are case-sensitive
- Cast with :: to get typed values

### FLATTEN output
- VALUE, INDEX, KEY, PATH, SEQ, THIS
- LATERAL FLATTEN(input => v:items) → one row per element
- OUTER => TRUE keeps rows with empty arrays
- RECURSIVE => TRUE walks all levels

### Build JSON
- PARSE_JSON(string)
- OBJECT_CONSTRUCT / ARRAY_AGG

## Command reference
```sql
CREATE OR REPLACE TABLE raw_orders_json (v VARIANT);
COPY INTO raw_orders_json FROM @json_stage
  FILE_FORMAT = (TYPE = JSON STRIP_OUTER_ARRAY = TRUE);
SELECT v:order_id::NUMBER       AS order_id,
       v:customer.name::STRING  AS customer,
       i.value:sku::STRING      AS sku,
       i.value:qty::NUMBER      AS qty
FROM raw_orders_json, LATERAL FLATTEN(input => v:items) i;
SELECT f.path, f.key, f.value
FROM raw_orders_json, LATERAL FLATTEN(input => v, recursive => TRUE) f;
```

## Interview questions
**Q1. How do you read a nested JSON field?**  
Colon then dot notation, e.g. v:customer.address.city::STRING.

**Q2. What does LATERAL FLATTEN do?**  
Turns each element of an array (or object) into its own row, joined to the parent row.

**Q3. Why STRIP_OUTER_ARRAY?**  
To load each element of a top-level JSON array as a separate row.

**Q4. Are JSON keys case-sensitive in queries?**  
Yes; v:Name and v:name are different paths.

**Q5. How do you keep rows whose array is empty?**  
FLATTEN with OUTER => TRUE.

## Quick quiz
1. Which data type stores raw JSON in Snowflake?
   - A) STRING
   - B) VARIANT
   - C) JSONB
   - D) BLOB

2. Which FLATTEN column holds each element's content?
   - A) KEY
   - B) VALUE
   - C) PATH
   - D) SEQ

3. Which option loads a top-level JSON array as separate rows?
   - A) SKIP_HEADER
   - B) STRIP_OUTER_ARRAY
   - C) FLATTEN_ALL
   - D) SPLIT_ARRAY

<details><summary>Answers</summary>

1. **B**: VARIANT holds semi-structured data.  
2. **B**: VALUE holds the element; KEY/INDEX identify it.  
3. **B**: STRIP_OUTER_ARRAY removes the outer brackets.  

</details>

## Official Snowflake docs
- [Querying semi-structured data](https://docs.snowflake.com/en/user-guide/querying-semistructured)
- [FLATTEN](https://docs.snowflake.com/en/sql-reference/functions/flatten)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.