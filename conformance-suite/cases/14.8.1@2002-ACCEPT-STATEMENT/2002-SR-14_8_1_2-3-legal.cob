      *>--- conformance-case
      *> id: 2002-SR-14_8_1_2-3-legal
      *> rules: [2002-SR-14.8.1.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.2 SR3 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D.
          05 WS-Y  PIC 9(4).
          05 WS-M  PIC 99.
          05 WS-DD PIC 99.
       01 WS-N   PIC 9(8).
       01 WS-DOW PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT WS-D FROM DATE YYYYMMDD
           IF WS-M >= 1 AND WS-M <= 12
              AND WS-DD >= 1 AND WS-DD <= 31
              DISPLAY "GROUP OK"
           ELSE
              DISPLAY "GROUP BAD"
           END-IF
           ACCEPT WS-N FROM DATE YYYYMMDD
           IF WS-N > 19000000
              DISPLAY "NUMERIC OK"
           ELSE
              DISPLAY "NUMERIC BAD"
           END-IF
           ACCEPT WS-DOW FROM DAY-OF-WEEK
           IF WS-DOW >= 1 AND WS-DOW <= 7
              DISPLAY "DOW OK"
           ELSE
              DISPLAY "DOW BAD"
           END-IF
           STOP RUN.
