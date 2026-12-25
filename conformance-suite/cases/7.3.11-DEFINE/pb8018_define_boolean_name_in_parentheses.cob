*>--- conformance-case
*> id: pb8018_define_boolean_name_in_parentheses
*> rules: [SR-7.3.11.3-4, GR-7.3.11.4-7, GR-7.3.11.4-1]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.11.2 writes boolean-expression-1 as an operand of DEFINE, and by
*> §2023:8.8.2 p1 "a boolean expression enclosed in parentheses" is one, and BV stands for its literal (§2023:7.3.11.4 GR1), so B2 is B"1". The format of 2002 and
*> 2014 has no boolean expression: pb8018-define-boolean-name-in-parentheses-before-2023.
identification division.
program-id. PB8018B.
procedure division.
>>define bv as B"1"
>>define b2 as (bv)
>>if b2 = B"1"
display "SET"
>>end-if
stop run.
