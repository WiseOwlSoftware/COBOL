      *>--- conformance-case
      *> id: 2002-GR-13_16_53_3-8
      *> rules: [2002-GR-13.16.53.3-8]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-3]
      *> source-format: fixed
      *>---
      *> §2002:13.16.53.3 GR8 (SYNCHRONIZED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  A    PIC X.
           05  B    PIC S9(9) USAGE BINARY SYNCHRONIZED.
           05  C    PIC X.
       PROCEDURE DIVISION.
           MOVE "P" TO A
           MOVE 12345 TO B
           MOVE "Q" TO C
           IF GRP(FUNCTION LENGTH(GRP):1) = "Q"
              DISPLAY "LAST OK"
           ELSE
              DISPLAY "LAST BAD"
           END-IF
           IF GRP(1:1) = "P"
              DISPLAY "FIRST OK"
           ELSE
              DISPLAY "FIRST BAD"
           END-IF
           STOP RUN.
