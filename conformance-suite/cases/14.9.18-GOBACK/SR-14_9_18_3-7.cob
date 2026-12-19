      *>--- conformance-case
      *> id: SR-14_9_18_3-7
      *> rules: [SR-14.9.18.3-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.18.3 SR7 (GOBACK statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GBKLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       01  WS-COUNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO WS-COUNT
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "BEFORE GOBACK " WS-COUNT-E
           GOBACK WITH NORMAL STATUS 0.
           DISPLAY "AFTER GOBACK".
       END PROGRAM GBKLIT.
