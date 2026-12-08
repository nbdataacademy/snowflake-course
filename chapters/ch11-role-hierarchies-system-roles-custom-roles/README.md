# Chapter 11 · Role Hierarchies: System Roles, Custom Roles, Inheritance

*NB Data Academy · Snowflake Complete Course · Module 2: Access Management & Snowflake Objects*

> If your custom roles aren't granted to SYSADMIN, nobody can manage what they create. Here's the hierarchy done right.

## After this chapter you can
- Explain each system role and what it is for
- Build functional roles (engineer, analyst) and access roles
- Grant custom roles up to SYSADMIN
- Use secondary roles to combine privileges in one session
- Fix the classic 'object does not exist or not authorized' error

## Key concepts
### System roles
- ORGADMIN: organisation level
- ACCOUNTADMIN: top of the account (SYSADMIN + SECURITYADMIN)
- SECURITYADMIN: manage grants (MANAGE GRANTS)
- USERADMIN: create users and roles
- SYSADMIN: create warehouses & databases
- PUBLIC: granted to everyone

### Inheritance
- A role inherits privileges of roles granted to it
- Grant every custom role to SYSADMIN

### Patterns
- Access roles hold privileges on objects
- Functional roles get access roles
- Users get functional roles

## Command reference
```sql
USE ROLE USERADMIN;
CREATE ROLE IF NOT EXISTS DATA_ANALYST;
CREATE ROLE IF NOT EXISTS DATA_ENGINEER;
GRANT ROLE DATA_ANALYST TO ROLE DATA_ENGINEER;
GRANT ROLE DATA_ENGINEER TO ROLE SYSADMIN;
USE SECONDARY ROLES ALL;
SHOW GRANTS OF ROLE DATA_ANALYST;
```

## Interview questions
**Q1. Why grant custom roles to SYSADMIN?**  
So SYSADMIN (and ACCOUNTADMIN above it) inherit them and can manage objects those roles own.

**Q2. Which role should create users?**  
USERADMIN (or a role with CREATE USER).

**Q3. What are secondary roles?**  
Extra roles active in a session whose privileges apply alongside the primary role.

**Q4. What does SECURITYADMIN add over USERADMIN?**  
The MANAGE GRANTS privilege, to grant or revoke any privilege.

**Q5. Why avoid ACCOUNTADMIN for daily work?**  
It has the most power; mistakes affect the whole account. Keep it for a few admins with MFA.

## Quick quiz
1. Which system role is meant for creating users and roles?
   - A) SYSADMIN
   - B) USERADMIN
   - C) PUBLIC
   - D) ORGADMIN

2. Every custom role should ideally be granted to…
   - A) PUBLIC
   - B) SYSADMIN
   - C) ORGADMIN
   - D) No role

3. A role granted to another role…
   - A) Loses privileges
   - B) Passes its privileges up
   - C) Becomes PUBLIC
   - D) Is dropped

<details><summary>Answers</summary>

1. **B**: USERADMIN has CREATE USER and CREATE ROLE.  
2. **B**: Granting to SYSADMIN keeps the hierarchy manageable.  
3. **B**: The parent role inherits the child role's privileges.  

</details>

## Official Snowflake docs
- [Access control considerations](https://docs.snowflake.com/en/user-guide/security-access-control-considerations)
- [USE SECONDARY ROLES](https://docs.snowflake.com/en/sql-reference/sql/use-secondary-roles)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.