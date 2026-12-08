# ❄️ Snowflake Complete Course · NB Data Academy

Clone: `git clone https://github.com/nbdataacademy/snowflake-course.git`

Free, 40-chapter Snowflake course from beginner to pro: about 31 hours of video, a hands-on lab in every chapter, cheat sheets, interview questions and a capstone Bronze-Silver-Gold pipeline with Cortex AI.

- 🌐 Course page & downloads: https://nbdataacademy.com/courses/snowflake
- ▶️ YouTube playlist: https://www.youtube.com/playlist?list=PLHsoGtaQ1bww
- 🤝 Mentorship & mock interviews: https://topmate.io/nagendrababu_lakavathu
- 📘 The Snowflake Handbook (all chapters, one PDF): [`handbook/`](handbook/)
- ❓ 120-question quiz bank: [`quiz/quiz_bank.csv`](quiz/quiz_bank.csv)

## How to use this repo
1. Create a free 30-day Snowflake trial (Chapter 1 shows how).
2. Open a chapter folder, read `README.md`, keep `cheat-sheet.pdf` open while you watch.
3. Run `lab/CHxx_lab.sql` one statement at a time in Snowsight Workspaces, then run its clean-up section.

## Chapters
| # | Chapter | Status |
|---|---|---|
| 00 | [Snowflake Complete Course Overview & 40-Chapter Roadmap](chapters/ch00-snowflake-complete-course-overview-40-chapter/) | 📘 Overview |
| 01 | [Free Trial Setup, Snowsight Workspaces & NeuroNest AI Lab](chapters/ch01-free-trial-setup-snowsight-workspaces-neuronest/) | ✅ Lab + slides |
| 02 | [Shared-Disk vs Shared-Nothing vs Snowflake 3-Layer Design](chapters/ch02-shared-disk-vs-shared-nothing-vs/) | ✅ Lab + slides |
| 03 | [Virtual Warehouses, Sizes & Multi-Cluster Scaling Policies](chapters/ch03-virtual-warehouses-sizes-multi-cluster-scaling/) | ✅ Lab + slides |
| 04 | [First Database, Schema & Table + Public S3 CSV Bulk Load](chapters/ch04-first-database-schema-table-public-s3/) | ✅ Lab + slides |
| 05 | [Editions, Credits, Billing & ACCOUNT_USAGE Cost Audit](chapters/ch05-editions-credits-billing-account-usage-cost/) | ✅ Lab + slides |
| 06 | [Workload Isolation with Dedicated Virtual Warehouses](chapters/ch06-workload-isolation-with-dedicated-virtual-warehouses/) | 🧪 Lab + notes (slides with the video) |
| 07 | [Scale Up vs Scale Out: Resizing & Multi-Cluster Warehouses](chapters/ch07-scale-up-vs-scale-out-resizing/) | 🧪 Lab + notes (slides with the video) |
| 08 | [Snowflake Caching: Result, Warehouse & Metadata Cache](chapters/ch08-snowflake-caching-result-warehouse-metadata-cache/) | 🧪 Lab + notes (slides with the video) |
| 09 | [Micro-Partitions, Pruning & Clustering Keys Explained](chapters/ch09-micro-partitions-pruning-clustering-keys-explained/) | 🧪 Lab + notes (slides with the video) |
| 10 | [Access Control: RBAC, DAC, Securable Objects & Privileges](chapters/ch10-access-control-rbac-dac-securable-objects/) | 📝 Notes & cheat sheet (lab with the video) |
| 11 | [Role Hierarchies: System Roles, Custom Roles, Inheritance](chapters/ch11-role-hierarchies-system-roles-custom-roles/) | 📝 Notes & cheat sheet (lab with the video) |
| 12 | [Table Types: Permanent, Transient, Temporary & More](chapters/ch12-table-types-permanent-transient-temporary-more/) | 📝 Notes & cheat sheet (lab with the video) |
| 13 | [UDFs & Stored Procedures: SQL, Python & Secure Functions](chapters/ch13-udfs-stored-procedures-sql-python-secure/) | 📝 Notes & cheat sheet (lab with the video) |
| 14 | [Views vs Secure Views vs Materialized Views](chapters/ch14-views-vs-secure-views-vs-materialized/) | 📝 Notes & cheat sheet (lab with the video) |
| 15 | [Data Loading Techniques: Bulk, Continuous & Streaming](chapters/ch15-data-loading-techniques-bulk-continuous-streaming/) | 📝 Notes & cheat sheet (lab with the video) |
| 16 | [Snowflake Stages Deep Dive: User, Table, Named & External](chapters/ch16-snowflake-stages-deep-dive-user-table/) | 📝 Notes & cheat sheet (lab with the video) |
| 17 | [File Format Objects & COPY Transformations](chapters/ch17-file-format-objects-copy-transformations/) | 📝 Notes & cheat sheet (lab with the video) |
| 18 | [COPY INTO Error Handling: ON_ERROR, SIZE_LIMIT & FORCE](chapters/ch18-copy-into-error-handling-on-error/) | 📝 Notes & cheat sheet (lab with the video) |
| 19 | [VALIDATION_MODE, VALIDATE() & Logging Rejected Records](chapters/ch19-validation-mode-validate-logging-rejected-records/) | 📝 Notes & cheat sheet (lab with the video) |
| 20 | [Unloading Data: COPY INTO Location, Partitions & GET](chapters/ch20-unloading-data-copy-into-location-partitions/) | 📝 Notes & cheat sheet (lab with the video) |
| 21 | [Storage Integrations: AWS S3, Azure Blob & Google Cloud](chapters/ch21-storage-integrations-aws-s3-azure-blob/) | 📝 Notes & cheat sheet (lab with the video) |
| 22 | [Load & Query JSON: VARIANT, Paths & LATERAL FLATTEN](chapters/ch22-load-query-json-variant-paths-lateral/) | 📝 Notes & cheat sheet (lab with the video) |
| 23 | [Load Parquet with INFER_SCHEMA & MATCH_BY_COLUMN_NAME](chapters/ch23-load-parquet-with-infer-schema-match/) | 📝 Notes & cheat sheet (lab with the video) |
| 24 | [Snowpipe Auto-Ingest from S3: Setup & Troubleshooting](chapters/ch24-snowpipe-auto-ingest-from-s3-setup/) | 📝 Notes & cheat sheet (lab with the video) |
| 25 | [Dynamic Data Masking: Policies, Conditional & Tag-Based](chapters/ch25-dynamic-data-masking-policies-conditional-tag/) | 📝 Notes & cheat sheet (lab with the video) |
| 26 | [Snowsight Dashboards, Tableau & Partner Connect](chapters/ch26-snowsight-dashboards-tableau-partner-connect/) | 📝 Notes & cheat sheet (lab with the video) |
| 27 | [Secure Data Sharing: Shares, Reader Accounts & Listings](chapters/ch27-secure-data-sharing-shares-reader-accounts/) | 📝 Notes & cheat sheet (lab with the video) |
| 28 | [Time Travel: AT, BEFORE, UNDROP & Retention Periods](chapters/ch28-time-travel-at-before-undrop-retention/) | 📝 Notes & cheat sheet (lab with the video) |
| 29 | [Fail-safe Explained: 7-Day Recovery & Storage Cost](chapters/ch29-fail-safe-explained-7-day-recovery/) | 📝 Notes & cheat sheet (lab with the video) |
| 30 | [Zero-Copy Cloning: Tables, Schemas, Databases & SWAP](chapters/ch30-zero-copy-cloning-tables-schemas-databases/) | 📝 Notes & cheat sheet (lab with the video) |
| 31 | [Streams & Change Data Capture: Append-Only & Staleness](chapters/ch31-streams-change-data-capture-append-only/) | 📝 Notes & cheat sheet (lab with the video) |
| 32 | [Tasks & DAGs: CRON, Triggered & Serverless Tasks](chapters/ch32-tasks-dags-cron-triggered-serverless-tasks/) | 📝 Notes & cheat sheet (lab with the video) |
| 33 | [RBAC in Practice, Data Sampling & Resource Monitors](chapters/ch33-rbac-in-practice-data-sampling-resource/) | 📝 Notes & cheat sheet (lab with the video) |
| 34 | [Cortex AI Functions in SQL: AI_COMPLETE, AI_CLASSIFY](chapters/ch34-cortex-ai-functions-in-sql-ai/) | 📝 Notes & cheat sheet (lab with the video) |
| 35 | [Cortex Search & RAG: Chunk, Index & Answer from Your PDFs](chapters/ch35-cortex-search-rag-chunk-index-answer/) | 📝 Notes & cheat sheet (lab with the video) |
| 36 | [Cortex Analyst & Semantic Views: Text-to-SQL](chapters/ch36-cortex-analyst-semantic-views-text-to/) | 📝 Notes & cheat sheet (lab with the video) |
| 37 | [AI_EXTRACT, AI_PARSE_DOCUMENT & Cortex Guard](chapters/ch37-ai-extract-ai-parse-document-cortex/) | 📝 Notes & cheat sheet (lab with the video) |
| 38 | [Capstone 1: Bronze Ingestion with S3, Snowpipe & JSON](chapters/ch38-capstone-1-bronze-ingestion-with-s3/) | 📝 Notes & cheat sheet (lab with the video) |
| 39 | [Capstone 2: Silver Automation with Streams, Tasks, MERGE](chapters/ch39-capstone-2-silver-automation-with-streams/) | 📝 Notes & cheat sheet (lab with the video) |
| 40 | [Capstone Part 3: Gold Layer, Semantic View & AI Dashboard](chapters/ch40-capstone-part-3-gold-layer-semantic/) | 📝 Notes & cheat sheet (lab with the video) |

## Contributing
Found a mistake or a Snowflake change? Open an issue with the chapter number and a link to the docs.

## Notice
© 2026 NB Data Academy. See [NOTICE.md](NOTICE.md). Snowflake is a trademark of Snowflake Inc.; this is an independent course, not affiliated with or endorsed by Snowflake Inc.