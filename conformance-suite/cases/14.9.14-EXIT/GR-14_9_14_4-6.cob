      *>--- conformance-case
      *> id: GR-14_9_14_4-6
      *> rules: [GR-14.9.14.4-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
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
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1
           DISPLAY "AFTER P1 " WS-N
           PERFORM P1 THRU P2
           DISPLAY "AFTER THRU " WS-N
           STOP RUN.
       P1.
           ADD 1 TO WS-N
           IF WS-N > 0
              EXIT PARAGRAPH
           END-IF
           DISPLAY "NOT REACHED".
       P2.
           ADD 1 TO WS-N
           DISPLAY "IN P2 " WS-N.
