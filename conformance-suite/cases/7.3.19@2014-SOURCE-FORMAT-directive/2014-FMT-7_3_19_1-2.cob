      *>--- conformance-case
      *> id: 2014-FMT-7_3_19_1-2
      *> rules: [2014-FMT-7.3.19.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.19.1 (SOURCE FORMAT directive). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r52 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>SOURCE IS FIXED
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPD.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
