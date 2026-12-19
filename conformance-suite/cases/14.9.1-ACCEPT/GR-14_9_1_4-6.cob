      *>--- conformance-case
      *> id: GR-14_9_1_4-6
      *> rules: [GR-14.9.1.4-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.1.4 GR6 (ACCEPT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCDATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE-X PIC X(8).
       01 WS-DOW    PIC 9(3).
       01 WS-D.
          05 WS-YY  PIC 99.
          05 WS-MM  PIC 99.
          05 WS-DD  PIC 99.
       01 WS-T.
          05 WS-HH  PIC 99.
          05 WS-MI  PIC 99.
          05 WS-SS  PIC 99.
          05 WS-CS  PIC 99.
       PROCEDURE DIVISION.
           ACCEPT WS-DATE-X FROM DATE
           IF WS-DATE-X (7:2) = SPACES
              DISPLAY "PAD OK"
           ELSE
              DISPLAY "PAD BAD"
           END-IF
           IF WS-DATE-X (1:6) IS NUMERIC
              DISPLAY "DIGITS OK"
           ELSE
              DISPLAY "DIGITS BAD"
           END-IF
           ACCEPT WS-DOW FROM DAY-OF-WEEK
           IF WS-DOW >= 1 AND WS-DOW <= 7
              DISPLAY "DOW OK"
           ELSE
              DISPLAY "DOW BAD"
           END-IF
           ACCEPT WS-D FROM DATE
           IF WS-MM >= 1 AND WS-MM <= 12
              AND WS-DD >= 1 AND WS-DD <= 31
              DISPLAY "MONTH OK"
           ELSE
              DISPLAY "MONTH BAD"
           END-IF
           ACCEPT WS-T FROM TIME
           IF WS-HH <= 23 AND WS-MI <= 59
              DISPLAY "TIME OK"
           ELSE
              DISPLAY "TIME BAD"
           END-IF
           STOP RUN.
