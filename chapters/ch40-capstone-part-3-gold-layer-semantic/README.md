# Chapter 40 · Capstone Part 3: Gold Layer, Semantic View & AI Dashboard

*NB Data Academy · Snowflake Complete Course · Module 8: Capstone: Medallion Pipeline + AI*

> The finish line: Gold KPIs, a semantic view, natural-language questions and a dashboard your manager can use.

## After this chapter you can
- Model Gold facts and dimensions for reporting
- Publish a semantic view over Gold for Cortex Analyst
- Enrich data with AI_SENTIMENT and AI_CLASSIFY
- Build a Snowsight dashboard on Gold tables
- Secure, schedule and cost-check the whole pipeline

## Key concepts
### Gold rules
- Business-ready aggregates and star schema
- Named for the business (daily_revenue, customer_360)
- Read-only for analysts via roles

### AI layer
- Semantic view: metrics + dimensions + verified queries
- AI_SENTIMENT / AI_CLASSIFY on review text
- Cortex Analyst for natural-language questions

### Go-live checklist
- Masking on PII
- Resource monitor + budgets
- Task graph resumed and monitored
- Clone to DEV for changes
- Time Travel retention set on Gold

## Command reference
```sql
CREATE OR REPLACE TABLE gold.daily_revenue AS
SELECT DATE_TRUNC('day', updated_at) AS order_day, c.region,
       COUNT(*) AS orders, SUM(o.amount) AS revenue
FROM silver.orders o JOIN silver.customers c USING (customer_id)
GROUP BY 1, 2;
CREATE OR REPLACE TABLE gold.review_insights AS
SELECT review_id, product_id, AI_SENTIMENT(review_text) AS sentiment,
       AI_CLASSIFY(review_text, ['delivery', 'quality', 'price']):labels[0]::STRING AS theme
FROM silver.reviews;
```

## Interview questions
**Q1. What makes a table 'Gold'?**  
It's modelled for business use: aggregated, documented and governed.

**Q2. Why put a semantic view on Gold rather than Silver?**  
Gold already has business definitions, so text-to-SQL answers stay consistent.

**Q3. How do you keep AI costs predictable?**  
Run AI functions once in the pipeline, store the results, and track tokens and budgets.

**Q4. What do you check before go-live?**  
Access and masking, monitors and budgets, task health, retention and a DEV clone.

**Q5. How would you explain this project in an interview?**  
S3 → Snowpipe Bronze → stream + task MERGE Silver → Gold KPIs → semantic view + AI → dashboard.

## Quick quiz
1. In a medallion design, dashboards should read from…
   - A) Bronze
   - B) Silver
   - C) Gold
   - D) Stages

2. Best place to run AI_SENTIMENT on reviews?
   - A) In every dashboard view
   - B) Once, stored in a table
   - C) In Bronze
   - D) In the browser

3. Which object gives Cortex Analyst business meaning?
   - A) A stage
   - B) A semantic view
   - C) A pipe
   - D) A share

<details><summary>Answers</summary>

1. **C**: Gold holds business-ready tables.  
2. **B**: Store results once to avoid paying tokens on every view.  
3. **B**: Semantic views define metrics, dimensions and relationships.  

</details>

## Official Snowflake docs
- [Semantic views](https://docs.snowflake.com/en/user-guide/views-semantic/overview)
- [Snowsight dashboards](https://docs.snowflake.com/en/user-guide/ui-snowsight-dashboards)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.