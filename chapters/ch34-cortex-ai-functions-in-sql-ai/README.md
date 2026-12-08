# Chapter 34 · Cortex AI Functions in SQL: AI_COMPLETE, AI_CLASSIFY

*NB Data Academy · Snowflake Complete Course · Module 7: Cortex AI & Advanced Analytics*

> Sentiment, classification, translation and summaries over a million rows, in plain SQL, without your data leaving Snowflake.

## After this chapter you can
- Call AI_COMPLETE with a model and a prompt
- Classify, filter and score text with AI_CLASSIFY, AI_FILTER and AI_SENTIMENT
- Translate and summarise with AI_TRANSLATE and AI_SUMMARIZE_AGG
- Migrate legacy SNOWFLAKE.CORTEX.* calls to AI_* functions
- Control access and cost: token billing and the USE AI FUNCTIONS privilege

## Key concepts
### Core functions
- AI_COMPLETE: general generation
- AI_CLASSIFY: labels for text or images
- AI_FILTER: TRUE/FALSE in WHERE
- AI_SENTIMENT · AI_TRANSLATE · AI_SUMMARIZE_AGG · AI_AGG
- AI_EMBED · AI_SIMILARITY · AI_EXTRACT · AI_REDACT · AI_TRANSCRIBE

### Legacy → new
- COMPLETE → AI_COMPLETE
- CLASSIFY_TEXT → AI_CLASSIFY (read :labels[0])
- SENTIMENT → AI_SENTIMENT
- TRANSLATE → AI_TRANSLATE
- SUMMARIZE → AI_SUMMARIZE

### Access & cost
- Billed per token processed
- AI_COUNT_TOKENS to estimate
- USE AI FUNCTIONS privilege controls access
- Trials: AI features are off until a card is added

## Command reference
```sql
SELECT review_id,
       AI_COMPLETE('mistral-large3', 'Reply politely in 2 lines: ' || review_text) AS reply
FROM reviews LIMIT 5;
SELECT review_id, AI_SENTIMENT(review_text) AS sentiment FROM reviews;
SELECT AI_CLASSIFY(ticket_text, ['billing', 'bug', 'feature request']):labels[0]::STRING AS topic
FROM tickets;
SELECT * FROM tickets
WHERE AI_FILTER(PROMPT('Is this ticket asking for a refund? {0}', ticket_text));
SELECT AI_TRANSLATE(review_text, '', 'en') FROM reviews;  -- '' = auto-detect
SELECT AI_SUMMARIZE_AGG(review_text) FROM reviews WHERE product_id = 42;
```

## Interview questions
**Q1. Which function replaces SNOWFLAKE.CORTEX.COMPLETE?**  
AI_COMPLETE.

**Q2. How are Cortex AI functions billed?**  
By tokens processed, at a rate per model and function.

**Q3. How do you use an AI result in a WHERE clause?**  
AI_FILTER returns TRUE or FALSE.

**Q4. What changed in AI_CLASSIFY's output?**  
It returns labels as an array: read :labels[0] instead of :label.

**Q5. How do you limit who can call AI functions?**  
Grant or revoke the USE AI FUNCTIONS privilege (or per-function grants).

## Quick quiz
1. Which function replaces SNOWFLAKE.CORTEX.COMPLETE?
   - A) AI_GENERATE
   - B) AI_COMPLETE
   - C) LLM_COMPLETE
   - D) CORTEX_RUN

2. Which AI function returns TRUE/FALSE for WHERE clauses?
   - A) AI_CLASSIFY
   - B) AI_FILTER
   - C) AI_AGG
   - D) AI_EMBED

3. Cortex AI functions are billed by…
   - A) Rows
   - B) Tokens
   - C) Queries
   - D) Seconds

<details><summary>Answers</summary>

1. **B**: Snowflake's migration guide maps COMPLETE to AI_COMPLETE.  
2. **B**: AI_FILTER filters rows with natural language.  
3. **B**: Charges are based on tokens processed.  

</details>

## Official Snowflake docs
- [Cortex AI Functions](https://docs.snowflake.com/en/user-guide/snowflake-cortex/aisql)
- [Migrate legacy functions](https://docs.snowflake.com/en/user-guide/snowflake-cortex/aisql-migrate-legacy-functions)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.