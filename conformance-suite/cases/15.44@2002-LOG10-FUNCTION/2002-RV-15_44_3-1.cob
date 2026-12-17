      *>--- conformance-case
      *> id: 2002-RV-15_44_3-1
      *> rules: [2002-RV-15.44.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.44.3 RV1 (LOG10 function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOGTEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC 9.99.
       01 R2 PIC 9.99.
       PROCEDURE DIVISION.
           COMPUTE R1 ROUNDED = FUNCTION LOG10(100)
           COMPUTE R2 ROUNDED = FUNCTION LOG10(1000)
           DISPLAY R1
           DISPLAY R2
           STOP RUN.
