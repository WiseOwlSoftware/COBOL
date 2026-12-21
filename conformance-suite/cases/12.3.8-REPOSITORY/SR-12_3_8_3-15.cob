      *>--- conformance-case
      *> id: SR-12_3_8_3-15
      *> rules: [SR-12.3.8.3-15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.8.3 SR15 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELFREC IS RECURSIVE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SELFREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO WS-COUNT
           DISPLAY "LEVEL " WS-COUNT
           IF WS-COUNT < 3
               CALL SELFREC
           END-IF
           GOBACK.
       END PROGRAM SELFREC.
