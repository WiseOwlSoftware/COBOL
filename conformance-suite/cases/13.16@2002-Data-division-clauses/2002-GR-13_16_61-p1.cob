      *>--- conformance-case
      *> id: 2002-GR-13_16_61-p1
      *> rules: [2002-GR-13.16.61-p1, 2014-GR-13.18.33-p1,
      *>    2014-GR-13.18.63-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61 p1 (Data division clauses). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ABC".
       01 WS-N PIC 9(2) VALUE 42.
       01 WS-F PIC 9 VALUE 1.
          88 IS-ONE VALUE 1.
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY WS-A
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           IF IS-ONE
               DISPLAY "ONE"
           ELSE
               DISPLAY "NOT ONE"
           END-IF
           MOVE 2 TO WS-F
           IF IS-ONE
               DISPLAY "ONE"
           ELSE
               DISPLAY "NOT ONE"
           END-IF
           MOVE "XYZ" TO WS-A
           DISPLAY WS-A
           INITIALIZE WS-A ALL TO VALUE
           DISPLAY WS-A
           STOP RUN.
