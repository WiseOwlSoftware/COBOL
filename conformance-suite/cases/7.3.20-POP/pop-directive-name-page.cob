*>--- conformance-case
*> id: pop-directive-name-page
*> rules: [SR-7.3.20.3-1]
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.20.3 SR1 names the directives POP may not name, and PAGE is one of them: refused, COBOL1911.
identification division.
program-id. POPXPAGE.
procedure division.
>>pop page
stop run.
