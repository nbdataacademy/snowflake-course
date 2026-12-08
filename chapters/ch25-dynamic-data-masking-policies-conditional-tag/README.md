# Chapter 25 · Dynamic Data Masking: Policies, Conditional & Tag-Based

*NB Data Academy · Snowflake Complete Course · Module 5: Dynamic Data Masking & Visualisation*

> Same table, same query: HR sees the full email, analysts see *****@gmail.com. One masking policy does it.

## After this chapter you can
- Create a masking policy and attach it to a column
- Use IS_ROLE_IN_SESSION for role-aware rules
- Change, unset and replace a policy safely
- Write conditional masking that uses another column
- Scale with tag-based masking

## Key concepts
### Basics (Enterprise+)
- A schema-level policy object applied at query time
- Data on disk is not changed
- Policy input and return types must match the column

### Lifecycle
- ALTER TABLE … MODIFY COLUMN c SET MASKING POLICY p
- … UNSET MASKING POLICY
- ALTER MASKING POLICY p SET BODY -> … to change logic in place
- Can't replace a policy while it's attached

### Conditional masking
- Extra arguments in the signature
- SET MASKING POLICY p USING (col, other_col)

### Best practice
- IS_ROLE_IN_SESSION honours role hierarchy and secondary roles
- Tag-based: assign a policy to a tag, tag columns

## Command reference
```sql
CREATE OR REPLACE MASKING POLICY email_mask AS (val STRING) RETURNS STRING ->
  CASE WHEN IS_ROLE_IN_SESSION('PII_READER') THEN val
       ELSE REGEXP_REPLACE(val, '.+@', '*****@') END;
ALTER TABLE customers MODIFY COLUMN email SET MASKING POLICY email_mask;
ALTER TABLE customers MODIFY COLUMN email UNSET MASKING POLICY;
CREATE OR REPLACE MASKING POLICY phone_mask AS (val STRING, consent BOOLEAN)
  RETURNS STRING -> CASE WHEN consent THEN val ELSE '******' || RIGHT(val, 4) END;
ALTER TABLE customers MODIFY COLUMN phone
  SET MASKING POLICY phone_mask USING (phone, marketing_consent);
```

## Interview questions
**Q1. Does masking change stored data?**  
No; it's applied when the column is queried.

**Q2. Why prefer IS_ROLE_IN_SESSION over CURRENT_ROLE()?**  
It considers inherited and secondary roles, not just the primary role name.

**Q3. How do you update a policy that's attached to columns?**  
ALTER MASKING POLICY … SET BODY; CREATE OR REPLACE fails while it's attached.

**Q4. What is conditional masking?**  
A policy whose result depends on other columns passed with USING.

**Q5. Which edition is needed?**  
Enterprise or higher.

## Quick quiz
1. Masking policies need at least which edition?
   - A) Standard
   - B) Enterprise
   - C) Business Critical
   - D) VPS

2. Which clause passes extra columns to a conditional policy?
   - A) WITH
   - B) USING
   - C) INPUT
   - D) ARGS

3. Which function respects inherited roles in policies?
   - A) CURRENT_ROLE
   - B) IS_ROLE_IN_SESSION
   - C) CURRENT_USER
   - D) SYSTEM$ROLE

<details><summary>Answers</summary>

1. **B**: Column-level security is an Enterprise feature.  
2. **B**: SET MASKING POLICY p USING (col1, col2).  
3. **B**: IS_ROLE_IN_SESSION checks the active role hierarchy.  

</details>

## Official Snowflake docs
- [Dynamic Data Masking](https://docs.snowflake.com/en/user-guide/security-column-ddm-intro)
- [CREATE MASKING POLICY](https://docs.snowflake.com/en/sql-reference/sql/create-masking-policy)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.