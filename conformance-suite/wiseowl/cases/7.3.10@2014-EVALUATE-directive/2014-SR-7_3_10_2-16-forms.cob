*>--- conformance-case
*> id: 2014-SR-7_3_10_2-16-forms
*> rules: [2014-SR-7.3.10.2-16]
*> accept: [2014]
*> source-format: free
*> portable: unverified
*>---
*> §2014:7.3.10.2 SR16 with §2014:7.3.7.1 SR1 and SR2. 1:
*> thirty-three factors of 10**30 stay in the range of
*> §2014:8.8.1.3.1.1. 2: <> is one of the operators SR1a
*> gives for literals that are not numeric. 3: a boolean
*> condition (SR1b). 4: a complex condition (SR1d).
IDENTIFICATION DIVISION.
PROGRAM-ID. S4R16F.
PROCEDURE DIVISION.
MAIN-PARA.
>>DEFINE A AS 1000000000000000000000000000000
>>EVALUATE TRUE
>>WHEN A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * A * 0 = 0
    DISPLAY "1 IN RANGE"
>>WHEN OTHER
    DISPLAY "1 WRONG"
>>END-EVALUATE
>>EVALUATE TRUE
>>WHEN "AB" <> "AB"
    DISPLAY "2 WRONG"
>>WHEN "AB" <> "ab"
    DISPLAY "2 NOT EQUAL SYMBOL"
>>END-EVALUATE
>>EVALUATE TRUE
>>WHEN B"0"
    DISPLAY "3 WRONG"
>>WHEN NOT B"0"
    DISPLAY "3 BOOLEAN CONDITION"
>>END-EVALUATE
>>EVALUATE TRUE
>>WHEN NOT 1 = 2 AND (3 > 4 OR 5 >= 5)
    DISPLAY "4 COMPLEX CONDITION"
>>WHEN OTHER
    DISPLAY "4 WRONG"
>>END-EVALUATE
    STOP RUN.
