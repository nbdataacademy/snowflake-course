# Chapter 10 · Access Control: RBAC, DAC, Securable Objects & Privileges

*NB Data Academy · Snowflake Complete Course · Module 2: Access Management & Snowflake Objects*

> In Snowflake you never grant access to a person. You grant it to a role, and give the role to the person.

## After this chapter you can
- Explain DAC and RBAC and how Snowflake combines them
- Walk the securable-object hierarchy from account to column
- Grant USAGE on database and schema, then SELECT on tables
- Use future grants so new tables are covered automatically
- Audit who can see what with SHOW GRANTS

## Key concepts
### Model
- RBAC: privileges → roles → users
- DAC: every object has an owner role that controls it
- Users switch the active role with USE ROLE

### Securable hierarchy
- Account → Database → Schema → Table / View / Stage / …
- To read a table you need USAGE on DB + USAGE on schema + SELECT on table

### Useful grants
- GRANT … ON ALL TABLES IN SCHEMA (existing)
- GRANT … ON FUTURE TABLES IN SCHEMA (new ones)
- Managed access schemas: only the schema owner/SECURITYADMIN grant

## Command reference
```sql
USE ROLE USERADMIN;
CREATE ROLE IF NOT EXISTS ANALYST;
GRANT ROLE ANALYST TO USER <your_user>;
USE ROLE SECURITYADMIN;
GRANT USAGE ON DATABASE SALES_DB TO ROLE ANALYST;
GRANT USAGE ON SCHEMA SALES_DB.CORE TO ROLE ANALYST;
GRANT SELECT ON ALL TABLES IN SCHEMA SALES_DB.CORE TO ROLE ANALYST;
GRANT SELECT ON FUTURE TABLES IN SCHEMA SALES_DB.CORE TO ROLE ANALYST;
SHOW GRANTS TO ROLE ANALYST;
```

## Interview questions
**Q1. Can you grant a privilege directly to a user?**  
Snowflake's model is to grant privileges to roles and roles to users (database roles and user grants exist, but roles are the standard).

**Q2. What privileges are needed to SELECT from a table?**  
USAGE on its database and schema, plus SELECT on the table.

**Q3. What are future grants?**  
Grants applied automatically to objects created later in a schema or database.

**Q4. Who owns an object?**  
The role that created it, unless ownership is transferred.

**Q5. What is a managed access schema?**  
A schema where only the owner (or MANAGE GRANTS) can grant privileges on its objects.

## Quick quiz
1. To read a table, a role needs SELECT on it plus USAGE on…
   - A) Warehouse only
   - B) Database and schema
   - C) The account
   - D) Nothing else

2. Which grant covers tables created later in a schema?
   - A) ALL TABLES
   - B) FUTURE TABLES
   - C) NEW TABLES
   - D) AUTO TABLES

3. In RBAC, privileges are granted to…
   - A) Users
   - B) Roles
   - C) Warehouses
   - D) Sessions

<details><summary>Answers</summary>

1. **B**: USAGE on the parent database and schema is required (plus a warehouse to run the query).  
2. **B**: GRANT … ON FUTURE TABLES IN SCHEMA applies to new tables.  
3. **B**: Privileges go to roles; roles are granted to users.  

</details>

## Official Snowflake docs
- [Overview of access control](https://docs.snowflake.com/en/user-guide/security-access-control-overview)
- [GRANT <privileges>](https://docs.snowflake.com/en/sql-reference/sql/grant-privilege)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.