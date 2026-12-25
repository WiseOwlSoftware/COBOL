      *>--- conformance-case
      *> id: GR-14_9_1_4-9
      *> rules: [GR-14.9.1.4-9, SR-8.10-T4.2, 2014-FMT-14.9.1.1,
      *>    2014-GR-14.9.1.3-9, 2014-SR-8.10-T1.79]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.1.4 GR9 (ACCEPT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DAYTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(7).
       01 WS-D.
          05 WS-YY PIC 99.
          05 WS-DDD PIC 999.
       01 WS-L.
          05 WS-YYYY PIC 9(4).
          05 WS-LDDD PIC 999.
       PROCEDURE DIVISION.
           ACCEPT WS-X FROM DAY
           ACCEPT WS-D FROM DAY
           ACCEPT WS-L FROM DAY YYYYDDD
           IF WS-X(6:2) = SPACES AND WS-X(1:5) IS NUMERIC
              DISPLAY "LENGTH OK"
           ELSE
              DISPLAY "LENGTH BAD"
           END-IF
           IF WS-DDD >= 1 AND WS-DDD <= 366
              DISPLAY "DAY RANGE OK"
           ELSE
              DISPLAY "DAY RANGE BAD"
           END-IF
           IF FUNCTION MOD(WS-YYYY, 100) = WS-YY
              AND WS-DDD = WS-LDDD
              DISPLAY "MATCH OK"
           ELSE
              DISPLAY "MATCH BAD"
           END-IF
           STOP RUN.
