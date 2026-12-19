      *>--- conformance-case
      *> id: SR-14_9_7_3-1
      *> rules: [SR-14.9.7.3-1]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.7.3 SR1 (COMMIT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMMITOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9(2) VALUE 0.
       01  WS-COUNT-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO WS-COUNT
           COMMIT
           ADD 1 TO WS-COUNT
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "COUNT " WS-COUNT-E
           DISPLAY "COMMIT DONE"
           STOP RUN.
