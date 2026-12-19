      *>--- conformance-case
      *> id: SR-13_18_60_3-21
      *> rules: [SR-13.18.60.3-21]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.60.3 SR21 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTAGU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TAG     USAGE MESSAGE-TAG.
       01  WS-COUNT   PIC 9(2) VALUE 7.
       01  WS-COUNT-E PIC Z9.
       PROCEDURE DIVISION.
           ADD 1 TO WS-COUNT
           DISPLAY "MESSAGE-TAG DECLARED"
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY WS-COUNT-E
           STOP RUN.
