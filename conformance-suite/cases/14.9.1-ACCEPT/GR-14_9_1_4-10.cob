      *>--- conformance-case
      *> id: GR-14_9_1_4-10
      *> rules: [GR-14.9.1.4-10, 2014-FMT-14.9.1.1, 2014-GR-14.9.1.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.1.4 GR10 (ACCEPT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCDAY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(10).
       01 WS-N PIC 9(7).
       01 WS-R REDEFINES WS-N.
          05 WS-YYYY PIC 9(4).
          05 WS-DDD PIC 9(3).
       PROCEDURE DIVISION.
           MOVE ALL "*" TO WS-X
           ACCEPT WS-X FROM DAY YYYYDDD
           IF WS-X(1:7) IS NUMERIC
              DISPLAY "DIGITS OK"
           ELSE
              DISPLAY "DIGITS BAD"
           END-IF
           IF WS-X(8:3) = SPACES
              DISPLAY "LENGTH 7"
           ELSE
              DISPLAY "LENGTH BAD"
           END-IF
           MOVE ZERO TO WS-N
           ACCEPT WS-N FROM DAY YYYYDDD
           IF WS-DDD >= 1 AND WS-DDD <= 366
              DISPLAY "DAY IN RANGE"
           ELSE
              DISPLAY "DAY BAD"
           END-IF
           STOP RUN.
