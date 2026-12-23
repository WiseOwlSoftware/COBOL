*>--- conformance-case
*> id: cce-ordering-of-alphanumeric-literals
*> rules: [SR-7.3.8.2-1, 2002-SR-7.2.7.1-1, 2014-SR-7.3.7.1-1]
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.8.2 SR1 (§2014:7.3.7.1 SR1, §2002:7.2.7.1 SR1) says what a constant conditional expression is made of;
*> literals that are not numeric are compared for equality alone (a): refused, COBOL1619.
>>IF "a" LESS THAN "b"
>>END-IF
IDENTIFICATION DIVISION.
PROGRAM-ID. RC01ORD.
PROCEDURE DIVISION.
    STOP RUN.
