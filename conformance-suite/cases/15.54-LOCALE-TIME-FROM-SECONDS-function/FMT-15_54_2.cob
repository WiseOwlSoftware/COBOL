      *>--- conformance-case
      *> id: FMT-15_54_2
      *> rules: [FMT-15.54.2, 2014-FMT-15.50.1]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.54.2 (LOCALE-TIME-FROM-SECONDS function). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (checked against the 2023 text, §2023:15.54.4
      *> RV1) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LTFS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SECS PIC 9(5) VALUE 3723.
       01 WS-T PIC X(40).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS (WS-SECS) TO WS-T
           DISPLAY "ACCEPTED"
           STOP RUN.
