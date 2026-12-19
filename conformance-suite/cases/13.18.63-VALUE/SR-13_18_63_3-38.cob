      *>--- conformance-case
      *> id: SR-13_18_63_3-38
      *> rules: [SR-13.18.63.3-38]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.3 SR38 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T88THRU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 99 VALUE 0.
          88 IN-RANGE VALUE 3 THROUGH 7.
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2 TO WS-N
           PERFORM SHOW-IT
           MOVE 3 TO WS-N
           PERFORM SHOW-IT
           MOVE 7 TO WS-N
           PERFORM SHOW-IT
           MOVE 8 TO WS-N
           PERFORM SHOW-IT
           MOVE 0 TO WS-N
           SET IN-RANGE TO TRUE
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
       SHOW-IT.
           IF IN-RANGE
               MOVE WS-N TO WS-N-E
               DISPLAY WS-N-E " IN"
           ELSE
               MOVE WS-N TO WS-N-E
               DISPLAY WS-N-E " OUT"
           END-IF.
