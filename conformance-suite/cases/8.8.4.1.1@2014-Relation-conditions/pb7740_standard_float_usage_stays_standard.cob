*>--- conformance-case
*> id: pb7740_standard_float_usage_stays_standard
*> rules: [2014-GR-8.8.4.1.1.3-p3, 2014-GR-8.8.1.3-p1]
*> accept: [2014]
*> requires: [A.3-17, A.3-22, arithmetic-standard-2002]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7740, the other side. 2014 8.8.1.3 names the usages native arithmetic applies to under ARITHMETIC IS STANDARD:
*> binary-char, binary-short, binary-long, binary-double, float-short, float-long and float-extended. FLOAT-BINARY-64 is not
*> among them, so a comparison of one with a literal is by the algebraic value of each operand (2014 8.8.4.1.1.3): binary64 holds
*> 0.1000000000000000055..., which is greater than 0.1 and not equal to it. Beside a FLOAT-LONG item the comparison is native
*> ("one or both of the operands"), and the two hold the same binary64 value: equal.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7740B.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FB USAGE FLOAT-BINARY-64 VALUE 0.1.
   88 FB-TENTH VALUE 0.1.
01 FL USAGE FLOAT-LONG VALUE 0.1.
PROCEDURE DIVISION.
MAIN-PARA.
    IF FB = 0.1 DISPLAY "LITERAL   EQ" ELSE DISPLAY "LITERAL   NE" END-IF
    IF FB > 0.1 DISPLAY "GREATER   T" ELSE DISPLAY "GREATER   F" END-IF
    IF FB-TENTH DISPLAY "CONDITION T" ELSE DISPLAY "CONDITION F" END-IF
    IF FB = FL DISPLAY "NATIVE    EQ" ELSE DISPLAY "NATIVE    NE" END-IF
    STOP RUN.
