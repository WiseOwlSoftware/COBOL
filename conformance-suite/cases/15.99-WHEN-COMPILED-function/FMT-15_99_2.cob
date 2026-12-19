      *>--- conformance-case
      *> id: FMT-15_99_2
      *> rules: [FMT-15.99.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.99.2 (WHEN-COMPILED function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(21).
       01 WS-A-R REDEFINES WS-A.
          05 WS-DATE PIC 9(8).
          05 FILLER PIC X(13).
       01 WS-B PIC X(21).
       01 WS-LEN PIC 99.
       01 WS-TST PIC 9.
       PROCEDURE DIVISION.
           MOVE FUNCTION WHEN-COMPILED TO WS-A
           MOVE FUNCTION WHEN-COMPILED TO WS-B
           MOVE FUNCTION LENGTH(FUNCTION WHEN-COMPILED) TO WS-LEN
           DISPLAY WS-LEN
           IF WS-A = WS-B
              DISPLAY "SAME"
           ELSE
              DISPLAY "DIFFERENT"
           END-IF
           MOVE FUNCTION TEST-DATE-YYYYMMDD(WS-DATE) TO WS-TST
           DISPLAY WS-TST
           STOP RUN.
