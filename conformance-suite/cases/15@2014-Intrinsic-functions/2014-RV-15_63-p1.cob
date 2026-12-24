      *>--- conformance-case
      *> id: 2014-RV-15_63-p1
      *> rules: [2014-RV-15.63-p1]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.63 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r35 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVDE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE GER IS "de-DE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC ZZZ9.99.
       PROCEDURE DIVISION.
           MOVE FUNCTION NUMVAL-C("1.234,56" LOCALE GER) TO R
           DISPLAY R
           STOP RUN.
