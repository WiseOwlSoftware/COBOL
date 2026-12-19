      *>--- conformance-case
      *> id: SR-13_18_40_3-18
      *> rules: [SR-13.18.40.3-18]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.40.3 SR18 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SFIRST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC S9(3) VALUE -5.
       01 WS-ED  PIC -9(3).
       01 WS-U   PIC 9(3).
       01  WS-U-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           MOVE WS-NUM TO WS-U
           MOVE WS-U TO WS-U-E
           DISPLAY WS-U-E
           IF WS-NUM < 0
               DISPLAY "NEGATIVE"
           ELSE
               DISPLAY "NOT NEGATIVE"
           END-IF
           STOP RUN.
