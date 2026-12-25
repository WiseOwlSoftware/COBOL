*>--- conformance-case
*> id: infinite_base_of_a_power
*> rules: [GR-8.8.1.5.4-1, GR-8.8.1.5.4-2, GR-8.8.1.5.4-3, 2014-GR-8.8.1.5.3-2]
*> accept: {from: 2014}
*> requires: [A.3-3, A.3-17, A.3-46, A.4.12]
*> source-format: free
*>---
*> kb/Work PB9790. §2023:8.8.1.5.4 (§2014:8.8.1.5.3) gives a power its equivalent expression, evaluated by the rules of ISO/IEC 60559, for an
*> infinite base too: GR1 F ** 0 is 1; GR2a M ** 1 is M; GR2b, c and d are products, whose signs give (-infinity) ** 3 the minus sign
*> and (-infinity) ** 2 and ** 4 the plus sign; GR3 F ** -2 is 1 / infinity, which is zero. None of these operations is invalid and an
*> infinity is a value of the decimal128 format, so no condition exists: the declarative would name it. The last expression has one,
*> infinity - infinity, and R keeps 7.
>>TURN EC-DATA-INCOMPATIBLE EC-SIZE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. INFPOWER.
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
    DISPLAY "F ** 0"
    COMPUTE R = F ** 0
    PERFORM SHOW-R
    DISPLAY "M ** 1"
    COMPUTE R = M ** 1
    PERFORM SHOW-R
    DISPLAY "F ** 2"
    COMPUTE R = F ** 2
    PERFORM SHOW-R
    DISPLAY "M ** 2"
    COMPUTE R = M ** 2
    PERFORM SHOW-R
    DISPLAY "M ** 3"
    COMPUTE R = M ** 3
    PERFORM SHOW-R
    DISPLAY "M ** 4"
    COMPUTE R = M ** 4
    PERFORM SHOW-R
    DISPLAY "F ** -2"
    COMPUTE R = F ** -2
    PERFORM SHOW-R
    DISPLAY "F ** 2 - F ** 3"
    COMPUTE R = F ** 2 - F ** 3
    PERFORM SHOW-R
    STOP RUN.
SHOW-R.
    EVALUATE TRUE
        WHEN R = F DISPLAY "  INFINITY"
        WHEN R = M DISPLAY "  MINUS INFINITY"
        WHEN R = 0 DISPLAY "  ZERO"
        WHEN R = 1 DISPLAY "  ONE"
        WHEN R = 7 DISPLAY "  UNCHANGED"
        WHEN OTHER DISPLAY "  OTHER"
    END-EVALUATE
    MOVE 7 TO R.
