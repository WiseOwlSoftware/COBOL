*>--- conformance-case
*> id: 2014-SR-7_3_10_2-16-range-refused
*> rules: [2014-SR-7.3.10.2-16]
*> source-format: free
*> portable: unverified
*>---
*> §2014:7.3.10.2 SR16, §2014:7.3.7.1 SR2, §2014:7.3.5.1
*> SR1c: the arithmetic of a WHEN condition of EVALUATE TRUE.
*> A is 10**30; thirty-four of them make 10**1020, above
*> 10**1000 - 10**968 (§2014:8.8.1.3.1.1), "after each
*> operation", so the product by 0 does not help. Control:
*> 2014-SR-7_3_10_2-16-forms.
IDENTIFICATION DIVISION.
PROGRAM-ID. S4R16.
PROCEDURE DIVISION.
MAIN-PARA.
>>DEFINE A AS 1000000000000000000000000000000
>>EVALUATE TRUE
>>WHEN A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * 0 = 0
    DISPLAY "TAKEN"
>>END-EVALUATE
    STOP RUN.
