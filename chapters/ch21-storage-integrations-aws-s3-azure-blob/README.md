# Chapter 21 · Storage Integrations: AWS S3, Azure Blob & Google Cloud

*NB Data Academy · Snowflake Complete Course · Module 4: Cloud & Semi-Structured Loading*

> Never paste cloud keys into SQL again. One storage integration lets Snowflake reach your bucket through IAM.

## After this chapter you can
- Create a storage integration for S3, Azure and GCS
- Set up the AWS IAM role trust policy with the external ID
- Grant consent to Snowflake's Azure app
- Give Snowflake's GCS service account bucket access
- Create external stages that use the integration

## Key concepts
### Why
- No secret keys in stages or scripts
- Access controlled by your cloud IAM
- Limit paths with STORAGE_ALLOWED_LOCATIONS

### AWS
- STORAGE_AWS_ROLE_ARN = your IAM role
- DESC INTEGRATION → STORAGE_AWS_IAM_USER_ARN + STORAGE_AWS_EXTERNAL_ID
- Put both in the role's trust policy

### Azure
- AZURE_TENANT_ID
- Open AZURE_CONSENT_URL, then give the app Storage Blob Data role

### GCP
- DESC INTEGRATION → STORAGE_GCP_SERVICE_ACCOUNT
- Grant it a role on the bucket

### Who
- ACCOUNTADMIN or a role with CREATE INTEGRATION
- GRANT USAGE ON INTEGRATION to the stage-owning role

## Command reference
```sql
CREATE STORAGE INTEGRATION s3_int TYPE = EXTERNAL_STAGE
  STORAGE_PROVIDER = 'S3' ENABLED = TRUE
  STORAGE_AWS_ROLE_ARN = 'arn:aws:iam::<account_id>:role/<role_name>'
  STORAGE_ALLOWED_LOCATIONS = ('s3://<bucket>/raw/');
DESC INTEGRATION s3_int;
GRANT USAGE ON INTEGRATION s3_int TO ROLE SYSADMIN;
CREATE STAGE s3_raw URL = 's3://<bucket>/raw/' STORAGE_INTEGRATION = s3_int;
-- Azure: STORAGE_PROVIDER = 'AZURE' AZURE_TENANT_ID = '<tenant_id>'
--   STORAGE_ALLOWED_LOCATIONS = ('azure://<account>.blob.core.windows.net/<container>/')
-- GCP:   STORAGE_PROVIDER = 'GCS' STORAGE_ALLOWED_LOCATIONS = ('gcs://<bucket>/raw/')
```

## Interview questions
**Q1. What problem does a storage integration solve?**  
It replaces credentials in SQL with a trust relationship to a cloud IAM identity.

**Q2. Which two values go into the AWS trust policy?**  
STORAGE_AWS_IAM_USER_ARN and STORAGE_AWS_EXTERNAL_ID from DESC INTEGRATION.

**Q3. Who can create a storage integration?**  
ACCOUNTADMIN, or a role granted CREATE INTEGRATION.

**Q4. How do you restrict which buckets a stage can use?**  
STORAGE_ALLOWED_LOCATIONS (and STORAGE_BLOCKED_LOCATIONS).

**Q5. Does recreating the integration break AWS access?**  
Yes, it can change the external ID, so the trust policy must be updated.

## Quick quiz
1. Which command shows the IAM user ARN and external ID?
   - A) SHOW STAGES
   - B) DESC INTEGRATION
   - C) LIST @s3
   - D) GET_DDL

2. Storage integrations remove the need for…
   - A) Warehouses
   - B) Credentials in SQL
   - C) File formats
   - D) Roles

3. Which parameter limits the paths a stage may use?
   - A) STORAGE_ALLOWED_LOCATIONS
   - B) URL_FILTER
   - C) ALLOWED_PATHS
   - D) BUCKET_LIST

<details><summary>Answers</summary>

1. **B**: DESC INTEGRATION returns the values for the trust policy.  
2. **B**: Authentication is delegated to cloud IAM.  
3. **A**: STORAGE_ALLOWED_LOCATIONS whitelists paths.  

</details>

## Official Snowflake docs
- [Configure a storage integration (S3)](https://docs.snowflake.com/en/user-guide/data-load-s3-config-storage-integration)
- [CREATE STORAGE INTEGRATION](https://docs.snowflake.com/en/sql-reference/sql/create-storage-integration)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.