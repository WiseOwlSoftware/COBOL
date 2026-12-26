      *>--- conformance-case
      *> id: GR-14_9_14_4-6
      *> rules: [GR-14.9.14.4-6, SR-8.10-T3.3, 2014-GR-14.9.13.3-11,
      *>    2002-GR-14.8.13.3-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.4 GR6 (EXIT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1
           MOVE WS-N TO WS-N-E
           DISPLAY "AFTER P1 " WS-N-E
           PERFORM P1 THRU P2
           MOVE WS-N TO WS-N-E
           DISPLAY "AFTER THRU " WS-N-E
           STOP RUN.
       P1.
           ADD 1 TO WS-N
           IF WS-N > 0
              EXIT PARAGRAPH
           END-IF
           DISPLAY "NOT REACHED".
       P2.
           ADD 1 TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "IN P2 " WS-N-E.
