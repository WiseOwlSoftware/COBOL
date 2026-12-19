      *>--- conformance-case
      *> id: SR-13_16_3-18
      *> rules: [SR-13.16.3-18]
      *> accept: {from: 2023}
      *> requires: [A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.16.3 SR18 (Data description entry). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-DYN PIC X USAGE DISPLAY DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           MOVE "ABC" TO WS-DYN
           DISPLAY WS-DYN
           MOVE "HELLO WORLD" TO WS-DYN
           DISPLAY WS-DYN
           STOP RUN.
