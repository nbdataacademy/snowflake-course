# Chapter 26 · Snowsight Dashboards, Tableau & Partner Connect

*NB Data Academy · Snowflake Complete Course · Module 5: Dynamic Data Masking & Visualisation*

> Your data is in Snowflake. Now make it a chart a manager can read, inside Snowsight or in Tableau.

## After this chapter you can
- Build charts and a dashboard in Snowsight
- Connect Tableau to Snowflake with a dedicated role and warehouse
- Use a service user with key-pair or OAuth for BI tools
- Explore Partner Connect categories
- Keep BI costs down with a small, multi-cluster BI warehouse

## Key concepts
### Snowsight
- Charts from any query result (bar, line, scorecard, heatgrid…)
- Dashboards combine tiles with filters
- Share dashboards with roles or users

### Tableau
- Snowflake connector + account identifier
- Dedicated role, warehouse and service user
- Live vs extract: live hits the warehouse every view

### Auth for tools
- Use OAuth/SSO or key-pair for service users
- Password-only sign-in is being phased out; plan for MFA

### Partner Connect
- Trial-friendly integrations with partner tools
- Creates the role, warehouse and database the partner needs

## Command reference
```sql
USE ROLE USERADMIN;
CREATE ROLE IF NOT EXISTS BI_READER;
CREATE USER IF NOT EXISTS TABLEAU_SVC TYPE = SERVICE
  DEFAULT_ROLE = BI_READER DEFAULT_WAREHOUSE = BI_WH;
GRANT ROLE BI_READER TO USER TABLEAU_SVC;
ALTER USER TABLEAU_SVC SET RSA_PUBLIC_KEY = '<public_key>';
USE ROLE SECURITYADMIN;
GRANT USAGE ON WAREHOUSE BI_WH TO ROLE BI_READER;
```

## Interview questions
**Q1. Why give a BI tool its own warehouse?**  
To isolate its cost and concurrency from loading and engineering work.

**Q2. Live connection vs extract in Tableau?**  
Live queries Snowflake on every interaction; extracts copy data into Tableau and refresh on a schedule.

**Q3. How should a BI tool authenticate?**  
As a service user with key-pair or OAuth, not a person's password.

**Q4. What does Partner Connect set up?**  
A partner trial plus the Snowflake objects it needs (role, warehouse, database).

**Q5. Do Snowsight dashboards need a warehouse?**  
Yes, tiles run queries on a warehouse unless results are cached.

## Quick quiz
1. Which user TYPE fits a BI tool connection?
   - A) PERSON
   - B) SERVICE
   - C) ADMIN
   - D) READER

2. A Tableau live connection runs queries on…
   - A) Tableau Server
   - B) A Snowflake warehouse
   - C) The result cache only
   - D) S3

3. In Tableau, an extract connection means…
   - A) Every click queries Snowflake
   - B) Data is copied into Tableau
   - C) Masking is removed
   - D) No refresh is possible

<details><summary>Answers</summary>

1. **B**: TYPE = SERVICE users are for programs and can't use passwords.  
2. **B**: Live connections send SQL to your warehouse.  
3. **B**: Extracts copy data into Tableau and refresh on a schedule; live connections query Snowflake.  

</details>

## Official Snowflake docs
- [Visualizing data in Snowsight](https://docs.snowflake.com/en/user-guide/ui-snowsight-visualizations)
- [Snowflake Partner Connect](https://docs.snowflake.com/en/user-guide/ecosystem-partner-connect)
- [Key-pair authentication](https://docs.snowflake.com/en/user-guide/key-pair-auth)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.