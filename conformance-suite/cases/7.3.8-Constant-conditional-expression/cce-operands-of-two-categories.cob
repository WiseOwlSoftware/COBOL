*>--- conformance-case
*> id: cce-operands-of-two-categories
*> rules: [SR-7.3.8.2-1, 2002-SR-7.2.7.1-1, 2014-SR-7.3.7.1-1]
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.8.2 SR1 (§2014:7.3.7.1 SR1, §2002:7.2.7.1 SR1) says what a constant conditional expression is made of;
*> the operands of a relation are of the same category (a): refused, COBOL1619.
>>IF "1" = 1
>>END-IF
IDENTIFICATION DIVISION.
PROGRAM-ID. RC01CAT.
PROCEDURE DIVISION.
    STOP RUN.
