      *>--- conformance-case
      *> id: 2002-FMT-15_15_1
      *> rules: [2002-FMT-15.15.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.15.1 (COS function). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COSTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.99.
       PROCEDURE DIVISION.
           COMPUTE X ROUNDED = FUNCTION COS ( 0 )
           DISPLAY X
           STOP RUN.
