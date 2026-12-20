      *>--- conformance-case
      *> id: 2002-RV-15_59_3-1
      *> rules: [2002-RV-15.59.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.59.3 RV1 (ORD-MIN function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDMIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       01  R-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION ORD-MIN(5 9 1 7).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION ORD-MIN(8 6 9).
           MOVE R TO R-E
           DISPLAY R-E.
           STOP RUN.
