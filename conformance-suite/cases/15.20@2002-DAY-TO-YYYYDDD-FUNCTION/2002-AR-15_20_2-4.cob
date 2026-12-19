      *>--- conformance-case
      *> id: 2002-AR-15_20_2-4
      *> rules: [2002-AR-15.20.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.20.2 AR4 (DAY-TO-YYYYDDD function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Values are right: YEAR-TO-YYYY(50,100,1601)=1650 and
      *> (99,0,9999)=9999. But DISPLAY of unedited numeric WS-R1/WS-R2
      *> breaks the portability rule; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DAYYYDDD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-R1 PIC 9(7).
       01  WS-R2 PIC 9(7).
       01  WS-E1 PIC Z(6)9.
       01  WS-E2 PIC Z(6)9.
       PROCEDURE DIVISION.
           COMPUTE WS-R1 = FUNCTION DAY-TO-YYYYDDD(50001, 100, 1601)
           COMPUTE WS-R2 = FUNCTION DAY-TO-YYYYDDD(99365, 0, 9999)
           MOVE WS-R1 TO WS-E1
           MOVE WS-R2 TO WS-E2
           DISPLAY WS-E1
           DISPLAY WS-E2
           STOP RUN.
