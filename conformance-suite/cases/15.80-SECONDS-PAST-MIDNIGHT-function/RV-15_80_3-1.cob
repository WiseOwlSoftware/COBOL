      *>--- conformance-case
      *> id: RV-15_80_3-1
      *> rules: [RV-15.80.3-1, RV-15.6-T21.74, 2014-FMT-15.75.1,
      *>    RV-15.80.1-p2, 2014-RV-15.75.2-1, 2014-RV-15.6-T22.69]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.80.3 RV1 (SECONDS-PAST-MIDNIGHT function). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPMTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CD1.
          05 FILLER PIC X(8).
          05 H1     PIC 99.
          05 M1     PIC 99.
          05 S1     PIC 99.
          05 FILLER PIC X(7).
       01 CD2.
          05 FILLER PIC X(8).
          05 H2     PIC 99.
          05 M2     PIC 99.
          05 S2     PIC 99.
          05 FILLER PIC X(7).
       01 WS-S  PIC 9(6)V9(6).
       01 WS-T1 PIC 9(6).
       01 WS-T2 PIC 9(6).
       PROCEDURE DIVISION.
           MOVE FUNCTION CURRENT-DATE TO CD1
           COMPUTE WS-S = FUNCTION SECONDS-PAST-MIDNIGHT
           MOVE FUNCTION CURRENT-DATE TO CD2
           IF WS-S >= 0 AND WS-S <= 86400
              DISPLAY "IN RANGE"
           ELSE
              DISPLAY "OUT OF RANGE"
           END-IF
           COMPUTE WS-T1 = H1 * 3600 + M1 * 60 + S1
           COMPUTE WS-T2 = H2 * 3600 + M2 * 60 + S2
           IF WS-T2 < WS-T1
              OR (WS-S >= WS-T1 - 1 AND WS-S < WS-T2 + 2)
              DISPLAY "CONSISTENT"
           ELSE
              DISPLAY "INCONSISTENT"
           END-IF
           STOP RUN.
