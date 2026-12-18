      *>--- conformance-case
      *> id: 2002-SR-14_8_1_2-1-legal
      *> rules: [2002-SR-14.8.1.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.2 SR1 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCSR1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-DATE.
           05  WS-YYYY      PIC 9(4).
           05  WS-MM        PIC 9(2).
           05  WS-DD        PIC 9(2).
       01  WS-DOW           PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT WS-DATE FROM DATE YYYYMMDD
           IF WS-MM >= 1 AND WS-MM <= 12
              AND WS-DD >= 1 AND WS-DD <= 31
               DISPLAY "GROUP DATE OK"
           ELSE
               DISPLAY "GROUP DATE BAD"
           END-IF
           ACCEPT WS-DOW FROM DAY-OF-WEEK
           IF WS-DOW >= 1 AND WS-DOW <= 7
               DISPLAY "DAY OK"
           ELSE
               DISPLAY "DAY BAD"
           END-IF
           STOP RUN.
