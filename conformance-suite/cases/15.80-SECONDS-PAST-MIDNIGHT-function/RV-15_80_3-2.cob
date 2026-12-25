      *>--- conformance-case
      *> id: RV-15_80_3-2
      *> rules: [RV-15.80.3-2, 2014-RV-15.6-T22.69, 2014-RV-15.75.2-1,
      *>    2014-RV-15.75.2-2, RV-15.80.3-1, RV-15.6-T21.74]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.80.3 RV2 (SECONDS-PAST-MIDNIGHT function). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the WEAK drafts (checked against the 2023 text, §2023:15.80.3
      *> RV2) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPMTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SECS PIC 9(5)V9(6).
       01 WS-DIFF PIC S9(6)V9(6).
       01 WS-CD.
          05 WS-DATE PIC X(8).
          05 WS-HH PIC 99.
          05 WS-MI PIC 99.
          05 WS-SS PIC 99.
          05 FILLER PIC X(7).
       PROCEDURE DIVISION.
           MOVE FUNCTION CURRENT-DATE TO WS-CD
           MOVE FUNCTION SECONDS-PAST-MIDNIGHT TO WS-SECS
           COMPUTE WS-DIFF = WS-SECS -
               (WS-HH * 3600 + WS-MI * 60 + WS-SS)
           IF (WS-DIFF > -5 AND WS-DIFF < 5) OR WS-DIFF < -86390
               DISPLAY "SPM MATCHES LOCAL TIME"
           ELSE
               DISPLAY "SPM DOES NOT MATCH LOCAL TIME"
           END-IF
           STOP RUN.
