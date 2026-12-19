      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-6
      *> rules: [2002-GR-13.16.61.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.3 GR6 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 N PIC 9 VALUE 2.
          05 T OCCURS 1 TO 5 DEPENDING ON N.
             10 E PIC X VALUE "A".
       01  N-E PIC X.
       PROCEDURE DIVISION.
           MOVE N TO N-E
           DISPLAY N-E.
           MOVE 5 TO N.
           DISPLAY G.
           STOP RUN.
