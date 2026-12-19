      *>--- conformance-case
      *> id: AR-15_51_3-4
      *> rules: [AR-15.51.3-4]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.51.3 AR4 (LOCALE-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE MY-LOC IS "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-COMPARE("ABC" "ABC" MY-LOC) TO R
           DISPLAY "[" R "]"
           STOP RUN.
