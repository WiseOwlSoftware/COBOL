*>--- conformance-case
*> id: pb8018-define-boolean-name-in-parentheses-before-2023
*> rules: [2002-FMT-7.2.9.1, 2014-FMT-7.3.9.1]
*> source-format: free
*> portable: unverified
*>---
*> The operand of DEFINE is an arithmetic expression, a literal or PARAMETER (§2002:7.2.9.1; §2014:7.3.9.1). A
*> boolean variable's name in parentheses is "a boolean expression enclosed in parentheses" (§2002:8.8.2;
*> §2014:8.8.2) and none of the three: refused, COBOL0900. The name alone stands for its literal and is accepted.
identification division.
program-id. PB8018C.
procedure division.
>>define bv as B"1"
>>define b2 as (bv)
stop run.
