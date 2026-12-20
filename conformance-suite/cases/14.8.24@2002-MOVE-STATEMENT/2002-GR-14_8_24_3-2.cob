      *>--- conformance-case
      *> id: 2002-GR-14_8_24_3-2
      *> rules: [2002-GR-14.8.24.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.24.3 GR2 (MOVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPMOVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 G1 PIC X.
          05 G2 PIC 99.
       01 N PIC 9(3) VALUE 7.
       01 S.
          05 S1 PIC 99 VALUE 12.
          05 S2 PIC X(3) VALUE "ABC".
       01  G2-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE N TO G
           MOVE G2 TO G2-E
           DISPLAY G1 "/" G2-E
           MOVE S TO G
           DISPLAY G
           MOVE "XY1Z" TO G
           DISPLAY G
           STOP RUN.
