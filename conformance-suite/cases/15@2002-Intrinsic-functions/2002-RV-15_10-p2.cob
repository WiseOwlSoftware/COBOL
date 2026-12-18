      *>--- conformance-case
      *> id: 2002-RV-15_10-p2
      *> rules: [2002-RV-15.10-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.10 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9V99.
       01 S PIC 9.
       PROCEDURE DIVISION.
           COMPUTE R ROUNDED = FUNCTION ANNUITY(0, 4)
           DISPLAY R
           COMPUTE S ROUNDED = FUNCTION ATAN(0) + FUNCTION ASIN(0)
               + FUNCTION ACOS(1) + FUNCTION ANNUITY(0, 4) * 4
           DISPLAY S
           IF FUNCTION ANNUITY(0, 2) < 1
               DISPLAY "NUMERIC"
           END-IF
           STOP RUN.
