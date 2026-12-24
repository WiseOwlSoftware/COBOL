*>--- conformance-case
*> id: pb7742_quiet_nan_operand_signals_nothing
*> rules: [GR-8.8.1.5.2-1, 2014-GR-8.8.1.5-p1, 2014-GR-8.8.1.5-p3,
*>    2014-GR-8.8.1.5.1-p3, GR-8.8.1.5.1-p3]
*> accept: {from: 2014}
*> requires: [A.3-3, A.3-17, A.3-22, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7742, the quiet NaN. ISO/IEC/IEEE 60559 (clause 6.2 of 2011 and of 2020) gives an operation with a quiet NaN operand a quiet NaN and signals
*> no exception, so 2014 8.8.1.5 (2023 8.8.1.5.1) sets nothing: the statement completes, NOT ON SIZE ERROR runs and a floating-point resultant holds a
*> NaN. An equality relation signals nothing either and is false; an ordering relation over a NaN does signal the 'invalid operation'
*> state (7.1 of 2011, 7.2 of 2020), so EC-DATA-INCOMPATIBLE exists there. The declarative names both conditions: a wrong raise shows.
>>TURN EC-DATA-INCOMPATIBLE EC-SIZE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7742B.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 LONG-CHARS.
   05 LONG-HEX PIC X(8).
01 LONG-VIEW REDEFINES LONG-CHARS.
   05 J USAGE FLOAT-LONG.
01 SHORT-CHARS.
   05 SHORT-HEX PIC X(4).
01 SHORT-VIEW REDEFINES SHORT-CHARS.
   05 S USAGE FLOAT-SHORT.
01 R USAGE FLOAT-BINARY-64.
PROCEDURE DIVISION.
DECLARATIVES.
D-EC SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE EC-SIZE.
D-EC-P.
    DISPLAY "  " FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-PARA.
    MOVE X"7FF8000000000000" TO LONG-HEX
    MOVE X"7FC00000" TO SHORT-HEX
    DISPLAY "LONG"
    MOVE 0 TO R
    COMPUTE R = J * 2 - 1
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-COMPUTE
    PERFORM SHOW-R
    DISPLAY "SHORT"
    MOVE 0 TO R
    DIVIDE S BY 3 GIVING R
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-DIVIDE
    PERFORM SHOW-R
    DISPLAY "NO PHRASE"
    MOVE 0 TO R
    COMPUTE R = 3 / J
    PERFORM SHOW-R
    DISPLAY "FUNCTION"
    MOVE 0 TO R
    COMPUTE R = FUNCTION REM (J, 3)
    PERFORM SHOW-R
    DISPLAY "EQUALITY"
    IF J + 1 = J + 1 DISPLAY "  EQUAL" ELSE DISPLAY "  UNEQUAL" END-IF
    DISPLAY "ORDER"
    IF J + 1 > 0 DISPLAY "  GREATER" ELSE DISPLAY "  NOT GREATER" END-IF
    STOP RUN.
SHOW-R.
    IF R IS FLOAT-NOT-A-NUMBER-QUIET DISPLAY "  R IS A QUIET NAN" ELSE DISPLAY "  R IS " R END-IF.
