*>--- conformance-case
*> id: pop-directive-name-evaluate
*> rules: [SR-7.3.20.3-1]
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.20.3 SR1 names the directives POP may not name, and EVALUATE is one of them: refused, COBOL1911.
identification division.
program-id. POPXEVAL.
procedure division.
>>pop evaluate
stop run.
