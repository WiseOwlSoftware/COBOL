      *>--- conformance-case
      *> id: 2002-AR-15_73_2-1
      *> rules: [2002-AR-15.73.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.73.2 AR1 (TEST-DATE-YYYYMMDD function). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDYMD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9(8) VALUE 20021301.
       01 R PIC 9.
       01  R-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION TEST-DATE-YYYYMMDD(20040229)
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = FUNCTION TEST-DATE-YYYYMMDD(D)
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
