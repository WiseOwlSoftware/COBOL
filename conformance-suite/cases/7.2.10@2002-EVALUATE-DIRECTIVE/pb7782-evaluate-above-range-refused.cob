*>--- conformance-case
*> id: pb7782-evaluate-above-range-refused
*> rules: [2002-SR-7.2.10.2-14, 2014-SR-7.3.10.2-14]
*> source-format: free
*> portable: unverified
*>---
*> §2002:7.2.10.2 SR14 and §2014:7.3.10.2 SR14 - the arithmetic expressions of EVALUATE "shall be formed in accordance
*> with" the rules of compile-time arithmetic expressions. The expression stands in a WHEN phrase.
*> B is 10**30, so the product of thirty-four of them is 10**1020, above 10**1000 - 10**968 (§2002:8.8.1.3.1.1,
*> §2014:8.8.1.3.1.1). The range is asked "after each operation" (§2002:7.2.5.1 SR1c, §2014:7.3.5.1 SR1c), so the
*> multiplication by 0 does not help. Thirty-three of them, 10**990, are in range:
*> pb7782_directives_in_range.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7782F.
PROCEDURE DIVISION.
>>DEFINE B AS 1000000000000000000000000000000
>>EVALUATE 0
>>WHEN 0 * (B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B)
    DISPLAY "TAKEN"
>>END-EVALUATE
    STOP RUN.
