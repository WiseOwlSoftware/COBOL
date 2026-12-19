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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> program DISPLAYs FUNCTION MOD(WS-R 10000), an integer function
      *> result. The suite's portability rules forbid that; the value
      *> must be MOVEd to a numeric-edited item first; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTYMD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(8) VALUE 0.
       01 WS-Y PIC 9(4) VALUE 0.
       01 WS-E PIC Z(3)9.
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION DATE-TO-YYYYMMDD(991231 50)
           COMPUTE WS-Y = WS-R / 10000
           IF WS-Y > 1699 AND WS-Y < 10000
               DISPLAY "VALID"
           ELSE
               DISPLAY "INVALID"
           END-IF
           MOVE FUNCTION MOD(WS-R 10000) TO WS-E
           DISPLAY WS-E
           STOP RUN.
