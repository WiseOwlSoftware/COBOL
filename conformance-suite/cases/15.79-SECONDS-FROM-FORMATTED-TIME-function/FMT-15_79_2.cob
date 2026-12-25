      *>--- conformance-case
      *> id: FMT-15_79_2
      *> rules: [FMT-15.79.2, 2014-RV-15.6-T22.68, 2014-FMT-15.74.1,
      *>    RV-15.79.1-p2, 2014-AR-15.74.2-2, 2014-AR-15.74.2-3,
      *>    2014-RV-15.74.3-1, AR-15.79.3-2, AR-15.79.3-3,
      *>    RV-15.79.4-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.79.2 (SECONDS-FROM-FORMATTED-TIME function). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (checked against the 2023 text, §2023:15.79.3
      *> AR3) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SFFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SECS PIC 9(5).
       01  WS-SECS-E PIC ZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE WS-SECS =
               FUNCTION SECONDS-FROM-FORMATTED-TIME
                   ("hhmmss" "010203")
           MOVE WS-SECS TO WS-SECS-E
           DISPLAY WS-SECS-E
           COMPUTE WS-SECS =
               FUNCTION SECONDS-FROM-FORMATTED-TIME
                   ("hh:mm:ss" "23:59:59")
           MOVE WS-SECS TO WS-SECS-E
           DISPLAY WS-SECS-E
           STOP RUN.
