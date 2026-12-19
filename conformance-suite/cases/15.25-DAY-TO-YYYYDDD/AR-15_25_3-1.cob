      *>--- conformance-case
      *> id: AR-15_25_3-1
      *> rules: [AR-15.25.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.25.3 AR1 (DAY-TO-YYYYDDD function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DAYTOYD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R1 PIC 9(7).
       01 WS-R2 PIC 9(7).
       01 WS-R3 PIC 9(7).
       PROCEDURE DIVISION.
           COMPUTE WS-R1 = FUNCTION DAY-TO-YYYYDDD(95001, 50, 1995)
           COMPUTE WS-R2 = FUNCTION DAY-TO-YYYYDDD(10001, 50, 1995)
           COMPUTE WS-R3 = FUNCTION DAY-TO-YYYYDDD(99366, 50, 1995)
           DISPLAY WS-R1
           DISPLAY WS-R2
           DISPLAY WS-R3
           STOP RUN.
