      *>--- conformance-case
      *> id: 2014-GR-13_18_40_4-14
      *> rules: [2014-GR-13.18.40.4-14]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.4 GR14 (PICTURE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ER14H.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC 9(5)V999 VALUE 12345.678.
       01 L PIC ZZ9.99 LOCALE IS US SIZE IS 8.
       PROCEDURE DIVISION.
           MOVE S TO L
           DISPLAY "[" L "]"
           STOP RUN.
