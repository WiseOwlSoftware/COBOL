*>--- conformance-case
*> id: cce_every_form
*> rules: [SR-7.3.8.2-1, GR-7.3.8.3-1]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.8.2 SR1 a) to d): every form a constant conditional expression may take, each in a directive that
*> includes the line it selects. 7 / 2 is 3, the integer part (§2023:7.3.6.3 GR3), and AND is evaluated before OR
*> (§2023:8.8.4.10). The exclusive OR is new in 2023.
IDENTIFICATION DIVISION.
PROGRAM-ID. CCEFORMS.
PROCEDURE DIVISION.
>>IF "a" = 'a' AND "a" <> "A" AND "a" IS NOT EQUAL TO "a "
    DISPLAY "1 LITERALS"
>>END-IF
>>IF N"ab" = N"ab" AND B"10" = B"11" B-AND B"10"
    DISPLAY "2 NATIONAL BOOLEAN"
>>END-IF
>>IF 7 / 2 = 3 AND 2.5 > 2 AND -1 IS LESS THAN 0
    DISPLAY "3 ARITHMETIC"
>>END-IF
>>IF NOT B"0" AND B"1"
    DISPLAY "4 BOOLEAN CONDITION"
>>END-IF
>>IF (1 = 1 XOR 2 = 2) OR 3 = 3 AND 4 = 5
    DISPLAY "WRONG"
>>ELSE
    DISPLAY "5 PRECEDENCE"
>>END-IF
    STOP RUN.
