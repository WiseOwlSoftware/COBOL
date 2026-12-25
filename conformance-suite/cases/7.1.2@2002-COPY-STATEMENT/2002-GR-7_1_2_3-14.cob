      *>--- conformance-case
      *> id: 2002-GR-7_1_2_3-14
      *> rules: [2002-GR-7.1.2.3-14, 2014-GR-7.2.2.3-13, GR-7.2.3.4-12]
      *> accept: {from: 2002}
      *> files: [LIB1.cpy, LIB2.cpy, LIB3.cpy, LIB4.cpy, LIB5.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.3 GR14 (COPY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEST5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY LIB1.
           DISPLAY "END"
           STOP RUN.
