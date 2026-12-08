# Chapter 14 · Views vs Secure Views vs Materialized Views

*NB Data Academy · Snowflake Complete Course · Module 2: Access Management & Snowflake Objects*

> A view saves you typing. A materialized view saves you compute, and costs you storage and serverless credits. Pick wisely.

## After this chapter you can
- Create standard and secure views
- Explain when a secure view is required
- Build a materialized view and know its limits
- Understand MV maintenance cost
- Choose between a view, an MV and a dynamic table

## Key concepts
### Standard view
- A saved query; runs every time
- No extra storage; definition visible to users with access

### Secure view
- Hides the definition and blocks optimiser shortcuts that could leak data
- Required when sharing views with other accounts

### Materialized view (Enterprise+)
- Pre-computed and kept current automatically (serverless cost)
- Queries one table only: no joins
- No window functions or non-deterministic functions
- Best for frequent, expensive aggregations on slowly changing data

## Command reference
```sql
CREATE OR REPLACE VIEW v_orders AS
  SELECT order_id, customer_id, amount FROM orders;
CREATE OR REPLACE SECURE VIEW sv_orders AS
  SELECT order_id, amount FROM orders WHERE region = 'APAC';
CREATE OR REPLACE MATERIALIZED VIEW mv_daily_sales AS
  SELECT sale_date, SUM(amount) AS total FROM sales GROUP BY sale_date;
SELECT * FROM TABLE(INFORMATION_SCHEMA.MATERIALIZED_VIEW_REFRESH_HISTORY());
```

## Interview questions
**Q1. What's the main limitation of a materialized view?**  
It can query only one table (no joins), and some functions aren't allowed.

**Q2. Who pays to keep an MV up to date?**  
The account, through serverless credits for background maintenance.

**Q3. Why use a secure view?**  
To hide its definition and prevent data exposure through optimisations; required for sharing views.

**Q4. Does a standard view store data?**  
No; it runs its query each time.

**Q5. When would a dynamic table beat an MV?**  
When you need joins or multi-step transformations with a target freshness.

## Quick quiz
1. Which view type can't contain joins?
   - A) Standard view
   - B) Secure view
   - C) Materialized view
   - D) All of them

2. Which view type is required when sharing a view with another account?
   - A) Standard
   - B) Secure
   - C) Recursive
   - D) Temporary

3. Materialized views need at least which edition?
   - A) Standard
   - B) Enterprise
   - C) Business Critical
   - D) VPS

<details><summary>Answers</summary>

1. **C**: A materialized view can query only a single table.  
2. **B**: Shared views must be secure views (or secure MVs).  
3. **B**: Materialized views are an Enterprise edition feature.  

</details>

## Official Snowflake docs
- [Overview of views](https://docs.snowflake.com/en/user-guide/views-introduction)
- [Materialized views](https://docs.snowflake.com/en/user-guide/views-materialized)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.