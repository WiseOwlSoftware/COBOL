*>--- conformance-case
*> id: display-directive-nonnumeric-operand
*> rules: [SR-7.3.12.3-2]
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.12.3 SR2 has the arithmetic expression of the DISPLAY directive formed as §2023:7.3.6.2 SR1 says, and
*> there every operand is a fixed-point numeric literal or an expression of such operands: refused, COBOL1619.
identification division.
program-id. DISPARIB.
procedure division.
>>display 1 + "a"
stop run.
