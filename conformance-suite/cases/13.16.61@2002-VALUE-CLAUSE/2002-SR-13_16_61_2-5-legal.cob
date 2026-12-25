      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-5-legal
      *> rules: [2002-SR-13.16.61.2-5, 2014-SR-13.18.63.2-5,
      *>    2014-GR-13.18.63.3-7, SR-13.18.63.3-5, 2002-SR-13.16.61.2-12, 2014-SR-13.18.63.2-13, SR-13.18.63.3-14,
      *>    GR-13.18.63.4-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR5 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(5) VALUE N"AB".
       01 WS-G GROUP-USAGE NATIONAL VALUE N"ABCDEF".
          05 WS-G1 PIC N(3).
          05 WS-G2 PIC N(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-N = N"AB   "
              DISPLAY "ELEM OK"
           ELSE
              DISPLAY "ELEM BAD"
           END-IF
           IF FUNCTION LENGTH(WS-N) = 5
              DISPLAY "LEN OK"
           ELSE
              DISPLAY "LEN BAD"
           END-IF
           IF WS-G1 = N"ABC" AND WS-G2 = N"DEF"
              DISPLAY "GROUP OK"
           ELSE
              DISPLAY "GROUP BAD"
           END-IF
           STOP RUN.
