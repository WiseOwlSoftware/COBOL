*>--- conformance-case
*> id: standard_decimal_value_to_floating_point_formal
*> rules: [GR-14.2.3-9, 2014-GR-14.2.3-9]
*> accept: {from: 2014}
*> requires: [A.3-3, A.3-17]
*> source-format: free
*>---
*> kb/Work PB9790. §2023:14.2.3 GR9: an argument passed by content to a formal parameter the activating element knows is "a COMPUTE statement
*> without the ROUNDED phrase" into a record of that parameter's description. So the value of an expression of standard-decimal arithmetic
*> reaches a FLOAT-BINARY-64 formal as the value that COMPUTE stores in an item of that usage, over the item's whole range: 2.0E+300 has 301 integer digits,
*> 1.0E-50 has 50 fraction digits, and an infinity plus 1 is the infinity. An implementation that carries the value in a fixed-point container
*> ends the run unit at the first, and passes zero for the second. Each CALL passes the stored value and the expression; the
*> called program compares them.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDFLOATARG.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F USAGE FLOAT-BINARY-64.
01 R USAGE FLOAT-BINARY-64.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 1.0E+300 TO F
    DISPLAY "LARGE"
    COMPUTE R = F * 2
    CALL "SDFLOATCMP" AS NESTED USING BY CONTENT R F * 2
    DISPLAY "SMALL"
    COMPUTE R = 1.0E+250 / F
    CALL "SDFLOATCMP" AS NESTED USING BY CONTENT R 1.0E+250 / F
    DISPLAY "QUOTIENT"
    COMPUTE R = 1 / 3
    CALL "SDFLOATCMP" AS NESTED USING BY CONTENT R 1 / 3
    DISPLAY "INFINITE"
    SET CONTENT OF F TO FLOAT-INFINITY
    COMPUTE R = F + 1
    CALL "SDFLOATCMP" AS NESTED USING BY CONTENT R F + 1
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDFLOATCMP.
DATA DIVISION.
LINKAGE SECTION.
01 STORED USAGE FLOAT-BINARY-64.
01 PASSED USAGE FLOAT-BINARY-64.
PROCEDURE DIVISION USING STORED PASSED.
COMPARE-P.
    IF PASSED = STORED DISPLAY "  THE STORED VALUE" ELSE DISPLAY "  ANOTHER VALUE" END-IF
    IF PASSED > 0 DISPLAY "  POSITIVE" ELSE DISPLAY "  NOT POSITIVE" END-IF
    GOBACK.
END PROGRAM SDFLOATCMP.
END PROGRAM SDFLOATARG.
