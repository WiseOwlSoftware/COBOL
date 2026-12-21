      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_68-2
      *> rules: [2002-RV-15.5-T22.68]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 68 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDATE2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION TEST-DATE-YYYYMMDD (20000229)
           DISPLAY R
           COMPUTE R = FUNCTION TEST-DATE-YYYYMMDD (16000101)
           DISPLAY R
           COMPUTE R = FUNCTION TEST-DATE-YYYYMMDD (20001301)
           DISPLAY R
           COMPUTE R = FUNCTION TEST-DATE-YYYYMMDD (20020229)
           DISPLAY R
           STOP RUN.
