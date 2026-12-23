      *>--- conformance-case
      *> id: 2002-RV-15_35-p2-2
      *> rules: [2002-RV-15.35-p2, 2014-RV-15.6-T22.35,
      *>    2014-RV-15.41-p2, 2014-FMT-15.41.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.35 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(3) VALUE B"101".
       01 R PIC 9(4).
       01 M PIC 9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION FACTORIAL
              (FUNCTION INTEGER-OF-BOOLEAN(B))
           DISPLAY R
           MOVE FUNCTION MOD
              (FUNCTION INTEGER-OF-BOOLEAN(B) 3) TO M
           DISPLAY M
           STOP RUN.
