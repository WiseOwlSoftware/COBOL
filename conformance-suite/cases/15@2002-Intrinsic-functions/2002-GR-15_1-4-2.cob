      *>--- conformance-case
      *> id: 2002-GR-15_1-4-2
      *> rules: [2002-GR-15.1-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.1 GR4 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> A function of type numeric (ATAN, not an integer function) has
      *> an operational sign: ATAN(-1) is negative (about -0.7854).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC -9.99.
       PROCEDURE DIVISION.
           COMPUTE R ROUNDED = FUNCTION ATAN(-1)
           DISPLAY R
           IF FUNCTION ATAN(-1) < 0
              DISPLAY "NEG"
           END-IF
           STOP RUN.
