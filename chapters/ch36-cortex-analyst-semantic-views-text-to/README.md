# Chapter 36 · Cortex Analyst & Semantic Views: Text-to-SQL

*NB Data Academy · Snowflake Complete Course · Module 7: Cortex AI & Advanced Analytics*

> 'What was revenue by region last quarter?' Cortex Analyst answers in SQL, if your semantic view tells it what revenue means.

## After this chapter you can
- Explain why text-to-SQL needs a semantic layer
- Define logical tables, facts, dimensions and metrics
- Create a semantic view with SQL or YAML
- Query a semantic view with SEMANTIC_VIEW()
- Add verified queries and ask questions in natural language

## Key concepts
### Semantic views (recommended)
- Schema-level objects with RBAC and sharing
- Replace legacy YAML semantic model files on stages
- Create with SQL DDL, YAML (SYSTEM$CREATE_SEMANTIC_VIEW_FROM_YAML) or Snowsight

### Building blocks
- Logical tables with primary keys
- Relationships between tables
- Facts: row-level numbers
- Dimensions (incl. time)
- Metrics: aggregations like SUM(amount)
- Verified queries for trusted answers

### Use it
- Cortex Analyst REST API / Snowflake Intelligence
- SELECT … FROM SEMANTIC_VIEW(… DIMENSIONS … METRICS …)

## Command reference
```sql
CREATE OR REPLACE SEMANTIC VIEW sales_sv
  TABLES (
    orders    AS sales_db.gold.orders    PRIMARY KEY (order_id),
    customers AS sales_db.gold.customers PRIMARY KEY (customer_id))
  RELATIONSHIPS (orders (customer_id) REFERENCES customers)
  FACTS (orders.order_amount AS amount)
  DIMENSIONS (customers.customer_region AS region)
  METRICS (orders.total_revenue AS SUM(orders.order_amount));
SELECT * FROM SEMANTIC_VIEW(
    sales_sv
    DIMENSIONS customers.customer_region
    METRICS orders.total_revenue)
  ORDER BY customer_region;
```

## Interview questions
**Q1. Why does Cortex Analyst need a semantic model?**  
Table and column names don't carry business meaning; the semantic layer defines metrics, joins and synonyms.

**Q2. Semantic view vs YAML semantic model?**  
Semantic views are governed schema objects; YAML files on a stage are the legacy option.

**Q3. Fact vs metric?**  
A fact is a row-level value; a metric is an aggregation of facts.

**Q4. What are verified queries?**  
Trusted question-to-SQL pairs that guide and validate answers.

**Q5. Can you query a semantic view with SQL?**  
Yes, with SELECT … FROM SEMANTIC_VIEW(…).

## Quick quiz
1. For new Cortex Analyst projects, Snowflake recommends…
   - A) YAML files on a stage
   - B) Semantic views
   - C) Secure views
   - D) Materialized views

2. A metric in a semantic view is usually…
   - A) A raw column
   - B) An aggregation
   - C) A role
   - D) A stage

3. Which clause queries a semantic view?
   - A) FROM SEMANTIC_VIEW(…)
   - B) FROM ANALYST(…)
   - C) USING MODEL
   - D) ASK()

<details><summary>Answers</summary>

1. **B**: Semantic views are recommended; YAML models are kept for compatibility.  
2. **B**: Metrics aggregate facts, e.g. SUM(amount).  
3. **A**: SELECT … FROM SEMANTIC_VIEW(name DIMENSIONS … METRICS …).  

</details>

## Official Snowflake docs
- [Overview of semantic views](https://docs.snowflake.com/en/user-guide/views-semantic/overview)
- [Cortex Analyst](https://docs.snowflake.com/en/user-guide/snowflake-cortex/cortex-analyst)
- [YAML spec for semantic views](https://docs.snowflake.com/en/user-guide/views-semantic/semantic-view-yaml-spec)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.