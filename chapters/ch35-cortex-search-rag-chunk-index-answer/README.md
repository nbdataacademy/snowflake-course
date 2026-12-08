# Chapter 35 · Cortex Search & RAG: Chunk, Index & Answer from Your PDFs

*NB Data Academy · Snowflake Complete Course · Module 7: Cortex AI & Advanced Analytics*

> Ask your policy PDFs a question and get an answer with sources. Cortex Search plus AI_COMPLETE is RAG in pure SQL.

## After this chapter you can
- Parse PDFs with AI_PARSE_DOCUMENT
- Split text into chunks for retrieval
- Create a Cortex Search service with a target lag
- Test retrieval with SEARCH_PREVIEW
- Build a retrieval-augmented answer with AI_COMPLETE

## Key concepts
### Pipeline
- Stage PDFs → AI_PARSE_DOCUMENT → chunk → search service → retrieve → AI_COMPLETE

### Search service
- Hybrid search: vector + keyword, with re-ranking
- ON the text column; ATTRIBUTES for filters
- TARGET_LAG keeps the index fresh; WAREHOUSE builds it
- Embeddings are created for you

### Query
- SEARCH_PREVIEW in SQL for testing
- REST or Python API for apps
- Filters on ATTRIBUTES columns

### RAG tips
- Chunks of a few hundred to ~1,500 characters with overlap
- Pass the top 3–5 chunks as context
- Ask the model to cite the source file

## Command reference
```sql
CREATE OR REPLACE TABLE doc_chunks AS
SELECT d.relative_path, c.value::STRING AS chunk
FROM parsed_docs d,
     LATERAL FLATTEN(SNOWFLAKE.CORTEX.SPLIT_TEXT_RECURSIVE_CHARACTER(d.content, 'markdown', 1500, 200)) c;
CREATE OR REPLACE CORTEX SEARCH SERVICE policy_search
  ON chunk ATTRIBUTES relative_path
  WAREHOUSE = AI_WH TARGET_LAG = '1 hour'
  AS SELECT chunk, relative_path FROM doc_chunks;
SELECT PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW('<db>.<schema>.policy_search',
  '{"query": "refund window", "columns": ["chunk", "relative_path"], "limit": 3}'))['results'];
```

## Interview questions
**Q1. What is RAG?**  
Retrieval-augmented generation: retrieve relevant text first, then give it to the LLM as context.

**Q2. What kind of search does Cortex Search use?**  
Hybrid: vector and keyword search with semantic re-ranking.

**Q3. What does TARGET_LAG control?**  
How fresh the search index is compared with the source query.

**Q4. Is SEARCH_PREVIEW for production apps?**  
No; it's for testing. Apps use the REST or Python API.

**Q5. Why chunk documents?**  
Smaller passages retrieve more precisely and fit the model's context window.

## Quick quiz
1. Cortex Search combines vector search with…
   - A) Keyword search
   - B) Graph search
   - C) Regex only
   - D) Image search

2. Which setting keeps a search index fresh?
   - A) AUTO_SUSPEND
   - B) TARGET_LAG
   - C) REFRESH_RATE
   - D) SCHEDULE

3. SEARCH_PREVIEW is mainly meant for…
   - A) Production apps
   - B) Testing in SQL
   - C) Billing
   - D) Loading PDFs

<details><summary>Answers</summary>

1. **A**: It's a hybrid vector + keyword engine with re-ranking.  
2. **B**: TARGET_LAG sets the maximum staleness.  
3. **B**: Use the REST or Python API in applications.  

</details>

## Official Snowflake docs
- [Cortex Search overview](https://docs.snowflake.com/en/user-guide/snowflake-cortex/cortex-search/cortex-search-overview)
- [Query a Cortex Search service](https://docs.snowflake.com/en/user-guide/snowflake-cortex/cortex-search/query-cortex-search-service)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.