      *>--- conformance-case
      *> id: AR-15_90_3-1
      *> rules: [AR-15.90.3-1, 2014-AR-15.83.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.90.3 AR1 (TEST-DATE-YYYYMMDD function). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (checked against the 2023 text, §2023:15.90.3
      *> AR1) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE   PIC 9(8) VALUE 20240229.
       01 WS-RES    PIC 9.
       01  WS-RES-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE WS-RES = FUNCTION TEST-DATE-YYYYMMDD(WS-DATE)
           MOVE WS-RES TO WS-RES-E
           DISPLAY WS-RES-E
           COMPUTE WS-RES = FUNCTION TEST-DATE-YYYYMMDD(19991231)
           MOVE WS-RES TO WS-RES-E
           DISPLAY WS-RES-E
           COMPUTE WS-RES =
               FUNCTION TEST-DATE-YYYYMMDD(WS-DATE - 1)
           MOVE WS-RES TO WS-RES-E
           DISPLAY WS-RES-E
           STOP RUN.
