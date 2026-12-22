      *>--- conformance-case
      *> id: 2002-GR-13_16_47_3-1
      *> rules: [2002-GR-13.16.47.3-1, 2014-GR-13.18.49.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.47.3 GR1 (SAME AS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A.
           05 A1 PIC X(3).
           05 A2 PIC 9(2).
       01 WS-B SAME AS WS-A.
       PROCEDURE DIVISION.
           MOVE "ABC" TO A1 OF WS-A
           MOVE 12 TO A2 OF WS-A
           MOVE "XYZ" TO A1 OF WS-B
           MOVE 34 TO A2 OF WS-B
           DISPLAY WS-A
           DISPLAY WS-B
           DISPLAY A1 OF WS-B
           STOP RUN.
