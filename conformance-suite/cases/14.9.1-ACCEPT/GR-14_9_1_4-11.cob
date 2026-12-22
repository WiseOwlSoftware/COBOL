      *>--- conformance-case
      *> id: GR-14_9_1_4-11
      *> rules: [GR-14.9.1.4-11, 2014-FMT-14.9.1.1, 2014-GR-14.9.1.3-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.1.4 GR11 (ACCEPT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TIMECHK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TIME.
          05 WS-HH PIC 99.
          05 WS-MM PIC 99.
          05 WS-SS PIC 99.
          05 WS-CC PIC 99.
       01 WS-ALL REDEFINES WS-TIME PIC 9(8).
       PROCEDURE DIVISION.
           ACCEPT WS-TIME FROM TIME
           IF WS-ALL IS NUMERIC
              DISPLAY "NUMERIC OK"
           ELSE
              DISPLAY "NUMERIC BAD"
           END-IF
           IF WS-HH <= 23
              DISPLAY "HOURS OK"
           ELSE
              DISPLAY "HOURS BAD"
           END-IF
           IF WS-MM <= 59
              DISPLAY "MINUTES OK"
           ELSE
              DISPLAY "MINUTES BAD"
           END-IF
           IF WS-CC <= 99
              DISPLAY "HUNDREDTHS OK"
           ELSE
              DISPLAY "HUNDREDTHS BAD"
           END-IF
           STOP RUN.
