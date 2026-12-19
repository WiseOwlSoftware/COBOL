      *>--- conformance-case
      *> id: GR-14_9_1_4-8
      *> rules: [GR-14.9.1.4-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.1.4 GR8 (ACCEPT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE.
          05 WS-YEAR  PIC 9(4).
          05 WS-MONTH PIC 99.
          05 WS-DAY   PIC 99.
       01 WS-X PIC X(10).
       PROCEDURE DIVISION.
           ACCEPT WS-DATE FROM DATE YYYYMMDD
           IF WS-DATE IS NUMERIC
              DISPLAY "NUMERIC OK"
           ELSE
              DISPLAY "NUMERIC BAD"
           END-IF
           IF WS-MONTH >= 1 AND WS-MONTH <= 12
              DISPLAY "MONTH OK"
           ELSE
              DISPLAY "MONTH BAD"
           END-IF
           IF WS-DAY >= 1 AND WS-DAY <= 31
              DISPLAY "DAY OK"
           ELSE
              DISPLAY "DAY BAD"
           END-IF
           MOVE ALL "*" TO WS-X
           ACCEPT WS-X FROM DATE YYYYMMDD
           IF WS-X(1:8) IS NUMERIC AND WS-X(9:2) = SPACES
              DISPLAY "LENGTH 8 OK"
           ELSE
              DISPLAY "LENGTH BAD"
           END-IF
           STOP RUN.
