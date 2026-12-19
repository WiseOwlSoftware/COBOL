      *>--- conformance-case
      *> id: 2002-RV-15_59_3-2
      *> rules: [2002-RV-15.59.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.59.3 RV2 (ORD-MIN function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDMINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       01 A1 PIC X(3) VALUE "XY ".
       01 A2 PIC X(2) VALUE "XY".
       01  R-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD-MIN(5, 2.50, 2.5, 3) TO R
           MOVE R TO R-E
           DISPLAY "N1=" R-E
           MOVE FUNCTION ORD-MIN(-1, 0, -1.5) TO R
           MOVE R TO R-E
           DISPLAY "N2=" R-E
           MOVE FUNCTION ORD-MIN(A1, A2) TO R
           MOVE R TO R-E
           DISPLAY "A1=" R-E
           MOVE FUNCTION ORD-MIN(A2, A1) TO R
           MOVE R TO R-E
           DISPLAY "A2=" R-E
           STOP RUN.
