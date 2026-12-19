      *>--- conformance-case
      *> id: SR-14_9_17_3-2
      *> rules: [SR-14.9.17.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.17.3 SR2 (GO TO statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTOLAST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE 1 TO WS-N DISPLAY "A" GO TO P3.
       P2.
           DISPLAY "SKIPPED".
       P3.
           MOVE WS-N TO WS-N-E
           DISPLAY "N=" WS-N-E.
           IF WS-N = 1
              ADD 1 TO WS-N
              GO TO P3
           END-IF.
           DISPLAY "END".
           STOP RUN.
