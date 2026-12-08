# ❄️ Snowflake Complete Data Engineering Course — Beginner to Production

[![YouTube](https://img.shields.io/badge/YouTube-@nbdataacademy-FF0000?style=for-the-badge&logo=youtube&logoColor=white)](https://www.youtube.com/@nbdataacademy)
[![Website](https://img.shields.io/badge/Website-nbdataacademy.com-0EA5E9?style=for-the-badge&logo=google-chrome&logoColor=white)](https://nbdataacademy.com)
[![Topmate](https://img.shields.io/badge/1:1_Mentorship-Topmate-F59E0B?style=for-the-badge&logo=calendly&logoColor=white)](https://topmate.io/nagendrababu_lakavathu)
[![Instagram](https://img.shields.io/badge/Instagram-@nbdataacademy-E4405F?style=for-the-badge&logo=instagram&logoColor=white)](https://www.instagram.com/nbdataacademy)
[![License: MIT](https://img.shields.io/badge/License-MIT-22C55E?style=for-the-badge)](LICENSE)

---

## 📖 About This Course

Welcome to the official code, study notes, and visual architecture repository for the **NB Data Academy Complete Snowflake Data Engineering Course** (**8 Modules | 40 Chapters | ~40 Hours**).

Designed to take you from **absolute zero** (setting up your 30-day Business Critical free trial) to **production-grade cloud data engineering**, every chapter follows a real-world industry scenario with hands-on SQL labs in **Snowsight Workspaces**, interview Q&A, and dark-themed **Excalidraw** visual diagrams.

### 📦 What Each Chapter Folder Contains
* `notes.md` — Structured concept summary, architecture takeaways, production best practices, and interview Q&A
* `lab.sql` — Clean, commented, runnable Snowflake SQL scripts with `X-SMALL` warehouse cost guardrails (`AUTO_SUSPEND = 60`)
* `diagrams/` — Excalidraw whiteboard architecture diagrams and visual traces
* `youtube-description.md` — Video timestamps, key commands, and reference links

---

## 📂 Repository Directory Tree

```text
snowflake-course/
├── README.md
├── LICENSE
├── 00-setup/
│   ├── trial-account-checklist.md
│   └── snowsight-workspaces-guide.md
├── 01-architecture-performance/
│   ├── ch01-trial-snowsight-aiops/
│   │   ├── notes.md
│   │   ├── lab.sql
│   │   ├── youtube-description.md
│   │   └── diagrams/
│   ├── ch02-shared-disk-nothing-architecture/
│   ├── ch03-virtual-warehouses-scaling-policies/
│   ├── ch04-first-database-table-s3-csv-load/
│   ├── ch05-editions-credits-billing/
│   ├── ch06-vertical-horizontal-scaling/
│   ├── ch07-query-caching-layers/
│   ├── ch08-micro-partitions-pruning/
│   └── ch09-clustering-keys-search-optimization/
├── 02-access-management-objects/
│   ├── ch10-rbac-hierarchy-system-roles/
│   ├── ch11-ownership-privileges-future-grants/
│   ├── ch12-databases-schemas-table-types/
│   ├── ch13-views-secure-materialized/
│   └── ch14-udfs-stored-procedures/
├── 03-data-movement-unloading/
│   ├── ch15-internal-stages-snowsql-put-get/
│   ├── ch16-file-formats-bulk-copy-into/
│   ├── ch17-load-validation-error-handling/
│   ├── ch18-data-unloading-partitioned-exports/
│   ├── ch19-snowsight-load-infer-schema/
│   └── ch20-cdc-patterns-merge-upserts/
├── 04-cloud-semi-structured/
│   ├── ch21-aws-s3-storage-integration/
│   ├── ch22-snowpipe-automated-ingestion/
│   ├── ch23-semi-structured-json-variant-flatten/
│   └── ch24-nested-cloud-json-pipelines/
├── 05-masking-visualization/
│   ├── ch25-dynamic-data-masking-policies/
│   ├── ch26-row-access-policies-object-tagging/
│   └── ch27-snowsight-dashboards-bi-connectors/
├── 06-sharing-protection-automation/
│   ├── ch28-time-travel-undrop-failsafe/
│   ├── ch29-zero-copy-cloning-dev-qa-prod/
│   ├── ch30-secure-data-sharing-marketplace/
│   ├── ch31-snowflake-streams-change-tracking/
│   ├── ch32-tasks-and-task-dags/
│   └── ch33-dynamic-tables-declarative-pipelines/
├── 07-cortex-ai-analytics/
│   ├── ch34-cortex-llm-functions/
│   ├── ch35-cortex-search-hybrid-rag/
│   ├── ch36-cortex-analyst-semantic-models/
│   ├── ch37-document-ai-unstructured-pipelines/
│   └── ch38-cortex-fine-tuning-ai-governance/
└── 08-capstone-project/
    ├── ch39-capstone-architecture-s3-medallion/
    └── ch40-capstone-automation-governance-cortex/
