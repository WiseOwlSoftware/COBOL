      *>--- conformance-case
      *> id: 2002-RV-15_59_3-3
      *> rules: [2002-RV-15.59.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.59.3 RV3 (ORD-MIN function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDMINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE WS-N = FUNCTION ORD-MIN(5 3 9 3)
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           COMPUTE WS-N = FUNCTION ORD-MIN(7 7 7)
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
