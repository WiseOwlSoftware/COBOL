      *>--- conformance-case
      *> id: 2002-AR-15_58_2-1-legal
      *> rules: [2002-AR-15.58.2-1, 2014-AR-15.3-p6, 2014-FMT-15.66.1,
      *>    2002-AR-15.2-p4, 2002-FMT-15.58.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.58.2 AR1 (ORD-MAX function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: RV1:
      *> ordinal of the greatest argument-1. R1=2, R2=4, R3=1 are right,
      *> but WS-R PIC 99 is an unedited numeric item, which the program
      *> DISPLAYs; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDMAXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A        PIC 9(3) VALUE 3.
       01  WS-B        PIC 9(3) VALUE 17.
       01  WS-C        PIC 9(3) VALUE 5.
       01  WS-TAB.
           05  WS-ELT  PIC S9(3) OCCURS 4 TIMES.
       01  WS-R        PIC 99.
       01  WS-E        PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-R = FUNCTION ORD-MAX(WS-A WS-B WS-C)
           MOVE WS-R TO WS-E
           DISPLAY "R1=" WS-E
           MOVE -4 TO WS-ELT (1)
           MOVE 2 TO WS-ELT (2)
           MOVE -9 TO WS-ELT (3)
           MOVE 11 TO WS-ELT (4)
           COMPUTE WS-R = FUNCTION ORD-MAX(WS-ELT (ALL))
           MOVE WS-R TO WS-E
           DISPLAY "R2=" WS-E
           COMPUTE WS-R = FUNCTION ORD-MAX(1.5 0.5 0.25)
           MOVE WS-R TO WS-E
           DISPLAY "R3=" WS-E
           STOP RUN.
