      *>--- conformance-case
      *> id: SR-13_18_40_3-7
      *> rules: [SR-13.18.40.3-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.40.3 SR7 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICLAST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-GROUP.
           05  WS-COMMA-END   PIC 9,999,.
           05  WS-POINT-END   PIC 999..
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1234 TO WS-COMMA-END
           MOVE 12 TO WS-POINT-END
           DISPLAY WS-COMMA-END
           DISPLAY WS-POINT-END
           STOP RUN.
