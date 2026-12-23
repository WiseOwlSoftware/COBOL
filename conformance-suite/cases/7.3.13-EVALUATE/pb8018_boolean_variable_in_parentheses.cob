*>--- conformance-case
*> id: pb8018_boolean_variable_in_parentheses
*> rules: [SR-7.3.13.3-15, SR-7.3.13.3-16, GR-7.3.11.4-1, 2002-SR-7.2.10.2-15, 2014-SR-7.3.10.2-15,
*>    2002-GR-7.2.9.3-1, 2014-GR-7.3.9.3-1]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.8.2 (§2014:8.8.2, §2002:8.8.2): "a boolean expression enclosed in parentheses" is a boolean expression,
*> and the name of a boolean variable stands where its literal is permitted (§2023:7.3.11.4 GR1; §2014:7.3.9.3 GR1;
*> §2002:7.2.9.3 GR1), so (BV) is (B"1") in the relation of >>IF, as the selection subject and as the selection
*> object.
identification division.
program-id. PB8018A.
procedure division.
>>define bv as B"1"
>>if (bv) = B"1"
display "IF"
>>end-if
>>evaluate (bv)
>>when (B"1")
display "SUBJECT"
>>end-evaluate
>>evaluate B"1"
>>when ((bv))
display "OBJECT"
>>end-evaluate
stop run.
