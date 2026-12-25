      *>--- conformance-case
      *> id: 2014-AR-15_20_2-6
      *> rules: [2014-AR-15.20.2-6, 2014-FMT-15.20.1, AR-15.23.3-6,
      *>    2002-AR-15.18.2-6, 2002-FMT-15.18.1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:15.20.2 AR6 (DATE-TO-YYYYMMDD function). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r22 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTYSUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y  PIC 9(4).
       01 A2 PIC S9(5).
       01 R  PIC 9(8).
       01 E  PIC Z(7)9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  CAUGHT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION CURRENT-DATE(1:4) TO Y
           COMPUTE A2 = 9999 - Y
           DISPLAY "SUM 9999"
           COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(101, A2)
           MOVE R TO E
           DISPLAY "  " E
           ADD 1 TO A2
           DISPLAY "SUM 10000"
           COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(101, A2)
           COMPUTE A2 = 1700 - Y
           DISPLAY "SUM 1700"
           COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(101, A2)
           MOVE R TO E
           DISPLAY "  " E
           SUBTRACT 1 FROM A2
           DISPLAY "SUM 1699"
           COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(101, A2)
           STOP RUN.
