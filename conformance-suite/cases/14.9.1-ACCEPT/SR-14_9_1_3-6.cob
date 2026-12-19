      *>--- conformance-case
      *> id: SR-14_9_1_3-6
      *> rules: [SR-14.9.1.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.1.3 SR6 (ACCEPT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE.
          05 WS-YYYY PIC 9(4).
          05 WS-MM   PIC 99.
          05 WS-DD   PIC 99.
       01 WS-DOW.
          05 WS-D    PIC 9.
       PROCEDURE DIVISION.
           ACCEPT WS-DATE FROM DATE YYYYMMDD
           IF WS-MM >= 1 AND WS-MM <= 12
              AND WS-DD >= 1 AND WS-DD <= 31
              DISPLAY "DATE OK"
           ELSE
              DISPLAY "DATE BAD"
           END-IF
           ACCEPT WS-DOW FROM DAY-OF-WEEK
           IF WS-D >= 1 AND WS-D <= 7
              DISPLAY "DOW OK"
           ELSE
              DISPLAY "DOW BAD"
           END-IF
           STOP RUN.
