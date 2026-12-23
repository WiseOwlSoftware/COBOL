*>--- conformance-case
*> id: display-directive-exponentiation
*> rules: [SR-7.3.12.3-2]
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.12.3 SR2 has the arithmetic expression of the DISPLAY directive formed as §2023:7.3.6.2 SR1 says, and
*> there the exponentiation operator is excluded: refused, COBOL1619.
identification division.
program-id. DISPARIA.
procedure division.
>>display 2 ** 3
stop run.
