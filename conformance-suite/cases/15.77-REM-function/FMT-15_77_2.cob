      *>--- conformance-case
      *> id: FMT-15_77_2
      *> rules: [FMT-15.77.2, RV-15.77.1-p2, 2014-FMT-15.72.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.77.2 (REM function). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the 2023 hand audit of the WEAK drafts (checked
      *> against the 2023 text, §2023:15.77.4 RV1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REMFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R      PIC 99.
       01  WS-R-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION REM (11 4)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           COMPUTE WS-R = FUNCTION REM (17 5)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           STOP RUN.
