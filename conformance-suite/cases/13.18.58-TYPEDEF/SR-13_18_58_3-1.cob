      *>--- conformance-case
      *> id: SR-13_18_58_3-1
      *> rules: [SR-13.18.58.3-1, 2014-FMT-13.16.1,
      *>    2014-SR-13.18.58.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.58.3 SR1 (TYPEDEF clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TSTRONG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PAIR-T TYPEDEF STRONG.
          05 PA PIC X(3).
          05 PB PIC 9(2).
       01 WS-P TYPE PAIR-T.
       01  PB-E1 PIC Z9.
       PROCEDURE DIVISION.
           MOVE "ABC" TO PA OF WS-P
           MOVE 42 TO PB OF WS-P
           DISPLAY PA OF WS-P
           MOVE PB OF WS-P TO PB-E1
           DISPLAY PB-E1
           STOP RUN.
       END PROGRAM TSTRONG.
