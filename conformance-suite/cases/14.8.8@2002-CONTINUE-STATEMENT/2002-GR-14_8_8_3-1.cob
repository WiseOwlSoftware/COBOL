      *>--- conformance-case
      *> id: 2002-GR-14_8_8_3-1
      *> rules: [2002-GR-14.8.8.3-1, 2014-SR-14.9.8.2-1,
      *>    2014-GR-14.9.8.3-1, 2002-SR-14.8.8.2-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.8.3 GR1 (CONTINUE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 1.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE".
           CONTINUE.
           IF WS-N = 1
               CONTINUE
           ELSE
               DISPLAY "WRONG"
           END-IF.
           CONTINUE
           ADD 1 TO WS-N.
           MOVE WS-N TO WS-N-E
           DISPLAY "AFTER " WS-N-E.
           STOP RUN.
