*>--- conformance-case
*> id: define_truncates_the_final_result
*> rules: [GR-7.3.11.4-6, 2002-GR-7.2.9.3-6, 2014-GR-7.3.9.3-6]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.6.3 GR3 (§2014:7.3.5.2 and §2002:7.2.5.2, GR2): "The final result of the arithmetic expression shall be
*> truncated to the integer part of the value", as the INTEGER-PART function does, toward zero. 7 / 2 * 2 is 7 (6
*> when a quotient is truncated early); -7 / 2 is -3 (-4 when truncated downward); 1.5 + 1.6 is 3 (2 when each
*> operand is); A is 7, so A / 2 * 2 is 7 again.
identification division.
program-id. DEFTRUNC.
procedure division.
>>define a as 7 / 2 * 2
>>define b as -7 / 2
>>define c as 1.5 + 1.6
>>define d as a / 2 * 2
>>if a = 7 and b = -3 and c = 3 and d = 7
display "TRUNCATED ONCE, TOWARD ZERO"
>>end-if
stop run.
