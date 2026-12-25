*>--- conformance-case
*> id: infinite_arguments_under_standard_decimal
*> rules: [RV-15.4.1-1, RV-15.88.4-1, RV-15.60.4-1, RV-15.62.4-1, RV-15.76.4-1, RV-15.77.4-1, RV-15.42.4-1, RV-15.98.4-1]
*> accept: {from: 2014}
*> requires: [A.3-3, A.3-17, A.3-46, A.4.12]
*> source-format: free
*>---
*> kb/Work PB9790. §2023:15.4.1 r1: under standard-decimal arithmetic "the returned value shall equal the value of the equivalent arithmetic
*> expression", so an infinite argument gives what that expression gives by ISO/IEC 60559, whose infinities the operations hold
*> (§2023:8.8.1.5.1, §2023:8.8.1.5.3). With F the infinity and M its negative:
*> - SUM (F 1) is F + 1, MEAN (F 1) (F + 1) / 2, MIDRANGE (F 1) (F + 1) / 2 and RANGE (F 1) F - 1: infinity, and no condition;
*> - SUM (F M) is F + M, RANGE (F F) F - F, FRACTION-PART (F) F - F (INTEGER-PART (F) being F), REM (F 3) F - 3 * F,
*>   REM (5 F) 5 - F * 0, MEAN (F M) (F + M) / 2 and VARIANCE (F 1), whose mean is F, begins with F - F: each has an invalid operation, for which
*>   "the EC-DATA-INCOMPATIBLE exception condition is set to exist" (§2023:8.8.1.5.1 p3). R keeps 7.
*> EC-DATA-NOT-FINITE is not checked, so each argument reaches its function.
>>TURN EC-DATA-INCOMPATIBLE EC-SIZE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. INFFUNC.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F USAGE FLOAT-BINARY-64.
01 M USAGE FLOAT-BINARY-64.
01 R USAGE FLOAT-BINARY-64.
PROCEDURE DIVISION.
DECLARATIVES.
D-EC SECTION.
    USE AFTER EXCEPTION CONDITION EC-ALL.
D-EC-P.
    DISPLAY "  " FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    SET CONTENT OF F TO FLOAT-INFINITY
    COMPUTE M = - F
    MOVE 7 TO R
    DISPLAY "SUM (F 1)"
    COMPUTE R = FUNCTION SUM (F 1)
    PERFORM SHOW-R
    DISPLAY "MEAN (F 1)"
    COMPUTE R = FUNCTION MEAN (F 1)
    PERFORM SHOW-R
    DISPLAY "MIDRANGE (F 1)"
    COMPUTE R = FUNCTION MIDRANGE (F 1)
    PERFORM SHOW-R
    DISPLAY "RANGE (F 1)"
    COMPUTE R = FUNCTION RANGE (F 1)
    PERFORM SHOW-R
    DISPLAY "SUM (F M)"
    COMPUTE R = FUNCTION SUM (F M)
    PERFORM SHOW-R
    DISPLAY "MEAN (F M)"
    COMPUTE R = FUNCTION MEAN (F M)
    PERFORM SHOW-R
    DISPLAY "RANGE (F F)"
    COMPUTE R = FUNCTION RANGE (F F)
    PERFORM SHOW-R
    DISPLAY "FRACTION-PART (F)"
    COMPUTE R = FUNCTION FRACTION-PART (F)
    PERFORM SHOW-R
    DISPLAY "REM (F 3)"
    COMPUTE R = FUNCTION REM (F 3)
    PERFORM SHOW-R
    DISPLAY "REM (5 F)"
    COMPUTE R = FUNCTION REM (5 F)
    PERFORM SHOW-R
    DISPLAY "VARIANCE (F 1)"
    COMPUTE R = FUNCTION VARIANCE (F 1)
    PERFORM SHOW-R
    DISPLAY "SUM (F M) IN A RELATION"
    IF FUNCTION SUM (F M) = 0 DISPLAY "  EQUAL" ELSE DISPLAY "  UNEQUAL" END-IF
    STOP RUN.
SHOW-R.
    EVALUATE TRUE
        WHEN R = F DISPLAY "  INFINITY"
        WHEN R = 7 DISPLAY "  UNCHANGED"
        WHEN OTHER DISPLAY "  OTHER"
    END-EVALUATE
    MOVE 7 TO R.
