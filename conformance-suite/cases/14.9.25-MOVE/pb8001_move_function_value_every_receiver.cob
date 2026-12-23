*>--- conformance-case
*> id: pb8001_move_function_value_every_receiver
*> rules: [GR-14.9.25.4-1, 2014-GR-14.9.24.3-1, 2002-GR-14.8.24.3-1]
*> accept: {from: 2002}
*> requires: [A.3-22]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.25.4 GR1 (§2014:14.9.24.3 GR1, §2002:14.8.24.3 GR1): "Literal-1 or the content of the data item referenced by identifier-1 is
*> moved to the data item referenced by each identifier-2". A numeric function's value is the same for every reference to it, so each
*> receiver of a MOVE with four receivers holds what a MOVE to it alone stores.
*> 1. a value of about 1.2E40 (a FLOAT-LONG argument), whose low-order digits the fixed-point receivers take;
*> 2. a value with digits on both sides of the point, more than either receiver has.
*> Why it can fail: a compiler that keeps the value in one item wide enough for the receivers has no such item for a set of these
*> descriptions, and one of them takes a rounded or cut value.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8001G.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F USAGE FLOAT-LONG.
01 N PIC S9(9) VALUE -9.
01 A1 PIC S9(5)V9(26).
01 A2 PIC S9(31).
01 A3 PIC SV9(31).
01 A4 USAGE FLOAT-LONG.
01 B1 PIC S9(5)V9(26).
01 B2 PIC S9(31).
01 B3 PIC SV9(31).
01 B4 USAGE FLOAT-LONG.
PROCEDURE DIVISION.
MAIN.
    MOVE 1.23456789E+40 TO F
    MOVE FUNCTION MAX(F N) TO A1 A2 A3 A4
    MOVE FUNCTION MAX(F N) TO B1
    MOVE FUNCTION MAX(F N) TO B2
    MOVE FUNCTION MAX(F N) TO B3
    MOVE FUNCTION MAX(F N) TO B4
    DISPLAY "1" WITH NO ADVANCING
    PERFORM SHOW-RESULT
    MOVE FUNCTION NUMVAL("1234567890123456.789012345678901") TO A1 A2 A3 A4
    MOVE FUNCTION NUMVAL("1234567890123456.789012345678901") TO B1
    MOVE FUNCTION NUMVAL("1234567890123456.789012345678901") TO B2
    MOVE FUNCTION NUMVAL("1234567890123456.789012345678901") TO B3
    MOVE FUNCTION NUMVAL("1234567890123456.789012345678901") TO B4
    DISPLAY "2" WITH NO ADVANCING
    PERFORM SHOW-RESULT
    STOP RUN.
SHOW-RESULT.
    IF A1 = B1 DISPLAY " SAME" WITH NO ADVANCING ELSE DISPLAY " OTHER" WITH NO ADVANCING END-IF
    IF A2 = B2 DISPLAY " SAME" WITH NO ADVANCING ELSE DISPLAY " OTHER" WITH NO ADVANCING END-IF
    IF A3 = B3 DISPLAY " SAME" WITH NO ADVANCING ELSE DISPLAY " OTHER" WITH NO ADVANCING END-IF
    IF A4 = B4 DISPLAY " SAME" ELSE DISPLAY " OTHER" END-IF.
