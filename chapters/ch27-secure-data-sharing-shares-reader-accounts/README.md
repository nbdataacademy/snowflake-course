# Chapter 27 · Secure Data Sharing: Shares, Reader Accounts & Listings

*NB Data Academy · Snowflake Complete Course · Module 6: Data Sharing, Protection & Automation*

> Share a 5 TB table with a partner in seconds, without copying a single byte. Here's how shares really work.

## After this chapter you can
- Create a share and grant database, schema and table access
- Add consumer accounts and create a database from the share
- Share secure views instead of raw tables
- Use reader accounts for partners without Snowflake
- Understand listings, the Marketplace and cross-region sharing

## Key concepts
### How it works
- No data copied: consumers read the provider's storage
- Consumers can't change shared data
- Consumers pay for their own compute; provider pays storage

### Provider steps
- CREATE SHARE
- GRANT USAGE on database and schema TO SHARE
- GRANT SELECT on objects TO SHARE
- ALTER SHARE … ADD ACCOUNTS

### Consumer
- CREATE DATABASE … FROM SHARE
- GRANT IMPORTED PRIVILEGES ON DATABASE to roles

### Extras
- Views must be secure views to be shared
- Reader accounts: provider-managed, provider pays compute
- Listings / Marketplace for discovery and other regions

## Command reference
```sql
CREATE SHARE sales_share;
GRANT USAGE ON DATABASE sales_db TO SHARE sales_share;
GRANT USAGE ON SCHEMA sales_db.public TO SHARE sales_share;
GRANT SELECT ON TABLE sales_db.public.orders TO SHARE sales_share;
ALTER SHARE sales_share ADD ACCOUNTS = <org_name>.<account_name>;
-- consumer account:
CREATE DATABASE partner_sales FROM SHARE <provider_org>.<provider_account>.sales_share;
GRANT IMPORTED PRIVILEGES ON DATABASE partner_sales TO ROLE ANALYST;
```

## Interview questions
**Q1. Is data copied when you share it?**  
No; consumers query the provider's data in place.

**Q2. Who pays for queries on shared data?**  
The consumer's warehouse; for a reader account, the provider.

**Q3. Can a consumer update a shared table?**  
No; shared databases are read-only.

**Q4. Why must shared views be secure?**  
Secure views hide the definition and stop optimisations that could expose underlying data.

**Q5. How do you share with an account in another region?**  
Through a listing with cross-cloud auto-fulfillment, or by replicating the database.

## Quick quiz
1. Who pays compute when a normal consumer queries a share?
   - A) The provider
   - B) The consumer
   - C) Snowflake
   - D) Nobody

2. A consumer creates a database from a share with…
   - A) CLONE
   - B) FROM SHARE
   - C) IMPORT
   - D) ATTACH

3. Reader accounts are for partners who…
   - A) Use Snowflake
   - B) Don't have Snowflake
   - C) Need write access
   - D) Are in ORGADMIN

<details><summary>Answers</summary>

1. **B**: Consumers use their own warehouses.  
2. **B**: CREATE DATABASE … FROM SHARE provider.share.  
3. **B**: The provider creates and pays for reader accounts.  

</details>

## Official Snowflake docs
- [About Secure Data Sharing](https://docs.snowflake.com/en/user-guide/data-sharing-intro)
- [Reader accounts](https://docs.snowflake.com/en/user-guide/data-sharing-reader-create)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.