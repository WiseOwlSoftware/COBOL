      *>--- conformance-case
      *> id: 2002-AR-15_58_2-1-legal
      *> rules: [2002-AR-15.58.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.58.2 AR1 (ORD-MAX function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-R = FUNCTION ORD-MAX(WS-A WS-B WS-C)
           DISPLAY "R1=" WS-R
           MOVE -4 TO WS-ELT (1)
           MOVE 2 TO WS-ELT (2)
           MOVE -9 TO WS-ELT (3)
           MOVE 11 TO WS-ELT (4)
           COMPUTE WS-R = FUNCTION ORD-MAX(WS-ELT (ALL))
           DISPLAY "R2=" WS-R
           COMPUTE WS-R = FUNCTION ORD-MAX(1.5 -2 0.25)
           DISPLAY "R3=" WS-R
           STOP RUN.
