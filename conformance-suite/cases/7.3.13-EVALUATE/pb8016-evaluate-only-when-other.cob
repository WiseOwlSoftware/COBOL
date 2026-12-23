*>--- conformance-case
*> id: pb8016-evaluate-only-when-other
*> rules: [FMT-7.3.13.2, 2002-FMT-7.2.10.1, 2014-FMT-7.3.10.1]
*> source-format: free
*> portable: unverified
*>---
*> Format 1. The general format writes the WHEN phrase in braces with an ellipsis, so one is written at least, and
*> the WHEN OTHER phrase after them in brackets (§2023:7.3.13.2; §2014:7.3.10.1; §2002:7.2.10.1). An EVALUATE
*> directive whose only phrase is WHEN OTHER is refused, COBOL2649.
identification division.
program-id. PB8016A.
procedure division.
>>evaluate 1
>>when other
display "OTHER"
>>end-evaluate
stop run.
