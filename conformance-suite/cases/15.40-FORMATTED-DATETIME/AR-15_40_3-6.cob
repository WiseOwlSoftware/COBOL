      *>--- conformance-case
      *> id: AR-15_40_3-6
      *> rules: [AR-15.40.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.40.3 AR6 (FORMATTED-DATETIME function). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDTARG4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OUT PIC X(30).
       PROCEDURE DIVISION.
           MOVE FUNCTION FORMATTED-DATETIME
               ("YYYYMMDDThhmmss+hhmm" 1 3661 120) TO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT)
           MOVE FUNCTION FORMATTED-DATETIME
               ("YYYYMMDDThhmmss+hhmm" 1 3661 -300) TO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT)
           MOVE FUNCTION FORMATTED-DATETIME
               ("YYYYMMDDThhmmss" 1 3661) TO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT)
           STOP RUN.
