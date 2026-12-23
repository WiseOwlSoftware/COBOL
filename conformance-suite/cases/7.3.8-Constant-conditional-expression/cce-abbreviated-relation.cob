*>--- conformance-case
*> id: cce-abbreviated-relation
*> rules: [SR-7.3.8.2-1, 2002-SR-7.2.7.1-1, 2014-SR-7.3.7.1-1]
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.8.2 SR1 (§2014:7.3.7.1 SR1, §2002:7.2.7.1 SR1) says what a constant conditional expression is made of;
*> an abbreviated combined relation is excluded: refused, COBOL1619.
>>IF 3 > 1 AND < 5
>>END-IF
IDENTIFICATION DIVISION.
PROGRAM-ID. RC01ABB.
PROCEDURE DIVISION.
    STOP RUN.
