# Chapter 37 · AI_EXTRACT, AI_PARSE_DOCUMENT & Cortex Guard

*NB Data Academy · Snowflake Complete Course · Module 7: Cortex AI & Advanced Analytics*

> Document AI is retired. Invoice fields, tables and handwriting now come out of PDFs with one SQL function: AI_EXTRACT.

## After this chapter you can
- Extract fields and tables from invoices with AI_EXTRACT
- Get full text and layout with AI_PARSE_DOCUMENT
- Redact personal data with AI_REDACT
- Turn on Cortex Guard in AI_COMPLETE
- Migrate from Document AI !PREDICT to AI_EXTRACT

## Key concepts
### AI_EXTRACT
- Reads text, images and documents (PDF etc.) from a stage via TO_FILE
- responseFormat: key-question pairs, a list, or a JSON schema
- Handles tables, checkboxes and handwriting
- Token-based billing

### AI_PARSE_DOCUMENT
- OCR mode: text
- LAYOUT mode: text with structure for RAG

### Document AI
- UI and !PREDICT are decommissioned
- Use AI_EXTRACT instead (legacy models via AI_EXTRACT(model => …))

### Guardrails
- AI_COMPLETE model_parameters {'guardrails': TRUE} → Cortex Guard
- Filters unsafe output; extra input-token charge
- AI_REDACT removes PII before storing or sharing

## Command reference
```sql
SELECT relative_path,
       AI_EXTRACT(
         file => TO_FILE('@invoice_stage', relative_path),
         responseFormat => {'invoice_no': 'What is the invoice number?',
                            'total': 'What is the total amount due?'}) AS fields
FROM DIRECTORY(@invoice_stage);
SELECT AI_PARSE_DOCUMENT(TO_FILE('@invoice_stage', 'inv_001.pdf'), {'mode': 'LAYOUT'}):content::STRING;
SELECT AI_REDACT(note_text) FROM support_notes;
SELECT AI_COMPLETE(model => 'mistral-large3',
  prompt => 'Write a short reply about our return policy.',
  model_parameters => {'temperature': 0.2, 'max_tokens': 300, 'guardrails': TRUE});
```

## Interview questions
**Q1. What replaced Document AI?**  
AI_EXTRACT, an AI function powered by the arctic-extract model; the Document AI UI and !PREDICT are decommissioned.

**Q2. AI_EXTRACT vs AI_PARSE_DOCUMENT?**  
AI_EXTRACT pulls specific fields or tables; AI_PARSE_DOCUMENT returns the whole text or layout.

**Q3. What is Cortex Guard?**  
An AI_COMPLETE option that filters unsafe model responses.

**Q4. Does Cortex Guard cost extra?**  
Yes, compute based on input tokens, on top of AI_COMPLETE.

**Q5. How do you pass a staged file to an AI function?**  
TO_FILE('@stage', 'path') creates a FILE reference.

## Quick quiz
1. Which function now replaces Document AI extraction?
   - A) AI_PARSE_DOCUMENT
   - B) AI_EXTRACT
   - C) AI_CLASSIFY
   - D) AI_AGG

2. Cortex Guard is switched on in AI_COMPLETE with…
   - A) 'safe': TRUE
   - B) 'guardrails': TRUE
   - C) SAFE_MODE = ON
   - D) AI_GUARD()

3. Which function returns a document's full text with layout?
   - A) AI_EXTRACT
   - B) AI_PARSE_DOCUMENT
   - C) AI_EMBED
   - D) AI_FILTER

<details><summary>Answers</summary>

1. **B**: Snowflake standardised document extraction on AI_EXTRACT.  
2. **B**: Set guardrails to TRUE in model_parameters.  
3. **B**: Use LAYOUT mode for structure.  

</details>

## Official Snowflake docs
- [Cortex AI Functions: Documents](https://docs.snowflake.com/en/user-guide/snowflake-cortex/ai-documents)
- [AI_EXTRACT](https://docs.snowflake.com/en/sql-reference/functions/ai_extract)
- [Document AI decommission](https://docs.snowflake.com/en/release-notes/bcr-bundles/un-bundled/bcr-2156)

---
© 2026 NB Data Academy · https://nbdataacademy.com/courses/snowflake · Not affiliated with Snowflake Inc. Snowflake is a trademark of Snowflake Inc. Checked against docs.snowflake.com, December 2026.