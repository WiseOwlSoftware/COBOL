*>--- conformance-case
*> id: boolean_literal_in_parentheses
*> rules: [SR-7.3.13.3-15, 2002-SR-7.2.10.2-15, 2014-SR-7.3.10.2-15]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.8.2 (§2014:8.8.2, §2002:8.8.2): "a boolean expression enclosed in parentheses" is a boolean expression, so
*> a boolean literal in parentheses is one in the relation of >>IF, as the selection subject and as the selection
*> object of >>EVALUATE.
identification division.
program-id. RC02Z.
procedure division.
>>if (B"1") = B"1"
display "IF"
>>end-if
>>evaluate (B"1")
>>when (B"1")
display "WHEN"
>>end-evaluate
stop run.
