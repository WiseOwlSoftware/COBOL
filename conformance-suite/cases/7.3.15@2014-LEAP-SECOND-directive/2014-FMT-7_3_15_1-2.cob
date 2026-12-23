      *>--- conformance-case
      *> id: 2014-FMT-7_3_15_1-2
      *> rules: [2014-FMT-7.3.15.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.15.1 (LEAP-SECOND directive). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>LEAP-SECOND OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEAPB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9.
       PROCEDURE DIVISION.
           COMPUTE T = FUNCTION TEST-FORMATTED-DATETIME
               ("hhmmss" "235960").
           DISPLAY T.
           STOP RUN.
