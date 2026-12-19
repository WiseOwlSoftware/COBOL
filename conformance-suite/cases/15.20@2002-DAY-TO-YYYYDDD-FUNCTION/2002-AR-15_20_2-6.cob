      *>--- conformance-case
      *> id: 2002-AR-15_20_2-6
      *> rules: [2002-AR-15.20.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.20.2 AR6 (DAY-TO-YYYYDDD function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: AR6:
      *> sum of argument-2 and argument-3 shall be less than 10000 and
      *> greater than 1699; the sums 1700 and 9999 give 1699001 and
      *> 9901001, but WS-RESULT PIC 9(7) is unedited numeric; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DAYBOUND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RESULT PIC Z(6)9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DAY-TO-YYYYDDD (99001 0 1700) TO WS-RESULT
           DISPLAY WS-RESULT
           MOVE FUNCTION DAY-TO-YYYYDDD (01001 0 9999) TO WS-RESULT
           DISPLAY WS-RESULT
           STOP RUN.
