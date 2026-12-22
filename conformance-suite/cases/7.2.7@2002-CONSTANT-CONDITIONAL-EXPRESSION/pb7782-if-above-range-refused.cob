*>--- conformance-case
*> id: pb7782-if-above-range-refused
*> rules: [2002-SR-7.2.7.1-2, 2014-SR-7.3.7.1-2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:7.2.7.1 SR2 and §2014:7.3.7.1 SR2 - the expression of a constant conditional expression "shall be formed in
*> accordance with" the rules of compile-time arithmetic expressions.
*> B is 10**30, so the product of thirty-four of them is 10**1020, above 10**1000 - 10**968 (§2002:8.8.1.3.1.1,
*> §2014:8.8.1.3.1.1). The range is asked "after each operation" (§2002:7.2.5.1 SR1c, §2014:7.3.5.1 SR1c), so the
*> multiplication by 0 does not help. Thirty-three of them, 10**990, are in range:
*> pb7782_directives_in_range.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7782D.
PROCEDURE DIVISION.
>>DEFINE B AS 1000000000000000000000000000000
>>IF 0 * (B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B) = 0
    DISPLAY "TAKEN"
>>END-IF
    STOP RUN.
