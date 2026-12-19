      *>--- conformance-case
      *> id: SR-14_9_1_3-3
      *> rules: [SR-14.9.1.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.1.3 SR3 (ACCEPT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCDATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE-X PIC X(8).
       01 WS-DATE-N.
          05 WS-YYYY PIC 9(4).
          05 WS-MM   PIC 9(2).
          05 WS-DD   PIC 9(2).
       PROCEDURE DIVISION.
           ACCEPT WS-DATE-X FROM DATE YYYYMMDD
           IF WS-DATE-X IS NUMERIC
               DISPLAY "ALPHANUMERIC NUMERIC"
           ELSE
               DISPLAY "ALPHANUMERIC NOT NUMERIC"
           END-IF
           ACCEPT WS-DATE-N FROM DATE YYYYMMDD
           IF WS-MM >= 1 AND WS-MM <= 12
               DISPLAY "MONTH OK"
           ELSE
               DISPLAY "MONTH BAD"
           END-IF
           IF WS-DD >= 1 AND WS-DD <= 31
               DISPLAY "DAY OK"
           ELSE
               DISPLAY "DAY BAD"
           END-IF
           STOP RUN.
