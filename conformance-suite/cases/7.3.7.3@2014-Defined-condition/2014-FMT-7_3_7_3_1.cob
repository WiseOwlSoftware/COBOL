      *>--- conformance-case
      *> id: 2014-FMT-7_3_7_3_1
      *> rules: [2014-FMT-7.3.7.3.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.7.3.1 (Defined condition). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NODEF.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF ZQX NOT DEFINED
           DISPLAY "OK"
       >>END-IF
           STOP RUN.
