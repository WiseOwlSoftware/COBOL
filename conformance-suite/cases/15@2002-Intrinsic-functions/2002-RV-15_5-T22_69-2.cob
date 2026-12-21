      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_69-2
      *> rules: [2002-RV-15.5-T22.69]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 69 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDAY2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION TEST-DAY-YYYYDDD (2004366)
           DISPLAY R
           COMPUTE R = FUNCTION TEST-DAY-YYYYDDD (1600100)
           DISPLAY R
           COMPUTE R = FUNCTION TEST-DAY-YYYYDDD (2003366)
           DISPLAY R
           COMPUTE R = FUNCTION TEST-DAY-YYYYDDD (2003000)
           DISPLAY R
           STOP RUN.
