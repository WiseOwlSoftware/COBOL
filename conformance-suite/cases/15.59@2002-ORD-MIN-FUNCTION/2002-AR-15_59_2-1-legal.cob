      *>--- conformance-case
      *> id: 2002-AR-15_59_2-1-legal
      *> rules: [2002-AR-15.59.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.59.2 AR1 (ORD-MIN function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDMINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9 VALUE 7.
       01 W-B PIC 9 VALUE 4.
       01 W-C PIC 9 VALUE 1.
       01 W-R PIC 9.
       01  W-R-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD-MIN (5 3 9) TO W-R
           MOVE W-R TO W-R-E
           DISPLAY W-R-E
           MOVE FUNCTION ORD-MIN (W-A W-B W-C) TO W-R
           MOVE W-R TO W-R-E
           DISPLAY W-R-E
           MOVE FUNCTION ORD-MIN (W-B W-A) TO W-R
           MOVE W-R TO W-R-E
           DISPLAY W-R-E
           STOP RUN.
