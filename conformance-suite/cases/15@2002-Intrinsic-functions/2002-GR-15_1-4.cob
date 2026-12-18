      *>--- conformance-case
      *> id: 2002-GR-15_1-4
      *> rules: [2002-GR-15.1-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.1 GR4 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFSIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC S9(3).
       01 E PIC -9(3).
       01 R PIC -9(3).
       PROCEDURE DIVISION.
           COMPUTE W = FUNCTION INTEGER(-3.5)
           MOVE W TO E
           DISPLAY E
           COMPUTE R = FUNCTION MIN(-5, 2)
           DISPLAY R
           IF FUNCTION MIN(-5, 2) < 0
              DISPLAY "NEG"
           ELSE
              DISPLAY "POS"
           END-IF
           STOP RUN.
