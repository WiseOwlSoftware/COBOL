      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_18-p1
      *> rules: [2002-GR-8.3.1.1.1.18-p1, 2014-GR-8.3.1.1.1.18-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1.18 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARANAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM 123
           PERFORM 00123
           PERFORM 123
           STOP RUN.
       00123.
           DISPLAY "PARA 00123".
       123.
           DISPLAY "PARA 123".
