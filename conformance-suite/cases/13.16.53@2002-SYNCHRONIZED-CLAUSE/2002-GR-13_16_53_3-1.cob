      *>--- conformance-case
      *> id: 2002-GR-13_16_53_3-1
      *> rules: [2002-GR-13.16.53.3-1, 2014-GR-13.18.55.3-1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-3, 2014-A.3-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.53.3 GR1 (SYNCHRONIZED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X VALUE "A".
          05 N PIC 9(4) USAGE BINARY SYNCHRONIZED VALUE 1234.
          05 Z PIC X VALUE "Z".
       01 B PIC X(100).
       PROCEDURE DIVISION.
           MOVE G TO B
           MOVE "X" TO A
           MOVE 0 TO N
           MOVE "Y" TO Z
           MOVE B TO G
           DISPLAY A
           DISPLAY N
           DISPLAY Z
           STOP RUN.
