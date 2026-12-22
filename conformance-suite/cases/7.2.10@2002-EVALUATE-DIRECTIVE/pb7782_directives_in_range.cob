*>--- conformance-case
*> id: pb7782_directives_in_range
*> rules: [2002-SR-7.2.10.2-14, 2002-SR-7.2.7.1-2, 2002-SR-7.2.9.2-3, 2014-SR-7.3.10.2-14, 2014-SR-7.3.7.1-2, 2014-SR-7.3.9.2-3]
*> accept: [2002, 2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:7.2.10.2 SR14, §2002:7.2.7.1 SR2, §2002:7.2.9.2 SR3 and their 2014 twins (§2014:7.3.10.2 SR14, §2014:7.3.7.1 SR2,
*> §2014:7.3.9.2 SR3): the arithmetic of EVALUATE, IF and DEFINE is a compile-time arithmetic expression, whose value after
*> each operation may reach 10**1000 - 10**968 (§2002:8.8.1.3.1.1, §2014:8.8.1.3.1.1).
*> B is 10**30 and the product of thirty-three of them 10**990, in range; times 0 it is 0. So the IF is TRUE, C is 0 and
*> the WHEN phrase matches the subject 0. The refused forms have one factor more: pb7782-if-above-range-refused,
*> pb7782-define-above-range-refused and pb7782-evaluate-above-range-refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7782G.
PROCEDURE DIVISION.
>>DEFINE B AS 1000000000000000000000000000000
>>IF 0 * (B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B) = 0
    DISPLAY "IF"
>>END-IF
>>DEFINE C AS 0 * (B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B)
>>IF C = 0
    DISPLAY "DEFINE"
>>END-IF
>>EVALUATE 0
>>WHEN 0 * (B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B * B)
    DISPLAY "WHEN"
>>END-EVALUATE
    STOP RUN.
