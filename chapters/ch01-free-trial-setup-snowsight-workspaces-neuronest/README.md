# Chapter 01 · Free Trial Setup, Snowsight Workspaces & NeuroNest AI Lab

*NB Data Academy · Snowflake Complete Course · Module 1: Snowflake Architecture & Performance Management*

> Your first 30 minutes in Snowflake decide whether your $400 of trial credit lasts 30 days or 3.

## After this chapter you can
- Create a 30-day free trial and choose the edition, cloud and region
- Find any page in Snowsight's navigation menu
- Switch roles and explain why SYSADMIN, not ACCOUNTADMIN, owns your objects
- Create an X-Small warehouse that stops billing on its own
- Run SQL in Workspaces and read Query History

## Key concepts
### Trial facts
- 30 days or $400 of usage, whichever ends first
- No card needed to sign up
- AI features are off on self-service trials until a card is added
- Pick cloud + region once: they can't change later

### Editions
- Standard → Enterprise → Business Critical → Virtual Private Snowflake (VPS)
- Higher editions add features and cost more per credit

### System roles
- ORGADMIN · ACCOUNTADMIN · SECURITYADMIN · USERADMIN · SYSADMIN · PUBLIC
- Build databases and warehouses as SYSADMIN
- Use ACCOUNTADMIN only for account-level admin

### Warehouses & credits
- X-Small = 1 credit/hour; each size up doubles it
- Billed per second, with a 60-second minimum each time it starts
- AUTO_SUSPEND (seconds) stops idle billing

## Command reference
```sql
USE ROLE SYSADMIN;
CREATE WAREHOUSE IF NOT EXISTS NBDA_LEARN_WH
  WAREHOUSE_SIZE = 'XSMALL' AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE INITIALLY_SUSPENDED = TRUE;
USE WAREHOUSE NBDA_LEARN_WH;
SELECT CURRENT_ACCOUNT(), CURRENT_REGION(), CURRENT_ROLE(), CURRENT_WAREHOUSE();
SHOW WAREHOUSES LIKE 'NBDA_LEARN_WH';
```

## Interview questions
**Q1. What happens to a trial when the free credit runs out before 30 days?**  
The trial ends; you must add billing to keep using the account.

**Q2. Why should objects be created as SYSADMIN rather than ACCOUNTADMIN?**  
SYSADMIN is the role meant to own databases and warehouses; ACCOUNTADMIN is reserved for account administration, so fewer people need it.

**Q3. How is warehouse time billed?**  
Per second, with a 60-second minimum every time the warehouse starts or resumes.

**Q4. What does AUTO_SUSPEND = 60 do?**  
Suspends the warehouse after 60 seconds with no activity, so it stops using credits.

**Q5. Which three layers make up Snowflake?**  
Database storage, query processing (virtual warehouses) and cloud services.

## Quick quiz
1. A Snowflake free trial ends after 30 days or when which happens first?
   - A) $400 of usage is used
   - B) 100 queries are run
   - C) 1 TB is stored
   - D) A warehouse is resized

2. Which role should own your databases and warehouses in a new account?
   - A) PUBLIC
   - B) SYSADMIN
   - C) ACCOUNTADMIN
   - D) ORGADMIN

3. An X-Small warehouse uses how many credits per hour while running?
   - A) 0.5
   - B) 1
   - C) 2
   - D) 4

<details><summary>Answers</summary>

1. **A**: The trial runs 30 days or until the free usage balance is used, whichever comes first.  
2. **B**: Snowflake recommends SYSADMIN for creating and owning warehouses and databases.  
3. **B**: X-Small is 1 credit/hour on standard warehouses; each larger size doubles the rate.  

</details>

## Official Snowflake docs
- [Trial accounts](https://docs.snowflake.com/en/user-guide/admin-trial-account)
- [Snowsight](https://docs.snowflake.com/en/user-guide/ui-snowsight)
- [Overview of warehouses](https://docs.snowflake.com/en/user-guide/warehouses-overview)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.