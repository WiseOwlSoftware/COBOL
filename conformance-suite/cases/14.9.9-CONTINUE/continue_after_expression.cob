*>--- conformance-case
*> id: continue_after_expression
*> rules: [FMT-14.9.9.2]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.9.2: CONTINUE AFTER arithmetic-expression-1 SECONDS takes a whole arithmetic expression (operators, parentheses,
*> a unary sign, a function). §2023:14.9.9.4 GR1 b) raises EC-CONTINUE-LESS-THAN-ZERO for a value below zero and nothing for zero, so each value
*> shows that the whole expression was evaluated: 1. is 0, 2. is -0.2, 3. is -0.5.
IDENTIFICATION DIVISION.
PROGRAM-ID. CONTAFEX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC S9(3)V99 VALUE -0.5.
PROCEDURE DIVISION.
MAIN.
>>TURN EC-CONTINUE-LESS-THAN-ZERO CHECKING ON
    CONTINUE AFTER N * N - 0.25 SECONDS
    DISPLAY "1 [" FUNCTION TRIM(FUNCTION EXCEPTION-STATUS) "]"
    CONTINUE AFTER (N + 0.4) * 2 SECONDS
    DISPLAY "2 [" FUNCTION TRIM(FUNCTION EXCEPTION-STATUS) "]"
    SET LAST EXCEPTION TO OFF
    CONTINUE AFTER - FUNCTION ABS(N) SECONDS
    DISPLAY "3 [" FUNCTION TRIM(FUNCTION EXCEPTION-STATUS) "]"
    STOP RUN.
