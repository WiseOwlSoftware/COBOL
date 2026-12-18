      *>--- conformance-case
      *> id: 2002-AR-15_18_2-6
      *> rules: [2002-AR-15.18.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.18.2 AR6 (DATE-TO-YYYYMMDD function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTYMD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(8).
       01 WS-Y PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION DATE-TO-YYYYMMDD(991231 50)
           COMPUTE WS-Y = WS-R / 10000
           IF WS-Y > 1699 AND WS-Y < 10000
               DISPLAY "VALID"
           ELSE
               DISPLAY "INVALID"
           END-IF
           DISPLAY FUNCTION MOD(WS-R 10000)
           STOP RUN.
